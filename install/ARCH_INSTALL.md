<!--
█ █▄░█ █▀ ▀█▀ ▄▀█ █░░ █░░
█ █░▀█ ▄█ ░█░ █▀█ █▄▄ █▄▄

Why: rebuild a machine from a blank disk to the Anubis desktop, in order. The
live-ISO and chroot steps can't live in chezmoi, so they are written down here.
-->
# Anubis: install from a blank disk

**From a blank disk to the Anubis desktop in seven phases**, each ending with
a check. Phases 0 to 4 make a bootable Arch with Btrfs subvolumes; 5 to 7 pick
the machine's profile, then install its packages, its `/etc` layer and the
dotfiles. What comes after (GRUB theme, apps, AI agent) is the fresh-machine
checklist in [docs/RUNBOOK.md](../docs/RUNBOOK.md); how it all fits is in
[docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md).

> **Not rehearsed end to end.** This order (profile, packages, `system/apply`,
> dotfiles) has not been run from a blank disk yet
> ([ADR 0024](../docs/adr/0024-vm-rehearsal-later.md)). The per-profile `chezmoi init`
> lines were rehearsed in a scratch config. Read each check, and fix this page
> when reality differs.

The worked example is the author's MSI Creator Z16 (UEFI, Intel + NVIDIA).
Change these for your machine:

| value | here | where it is used |
|---|---|---|
| disk | `/dev/nvme0n1` | Phase 2 (`DISK=`) |
| games partition | 500 GB ext4 at `/games` | Phase 2 (drop the third partition if you don't want one) |
| CPU vendor | `intel` | Phase 3 (`CPU=`), then asked by `chezmoi init` |
| time zone, locales, host name | `Africa/Cairo`, en_US + ar_EG, `Anubis` | Phase 4 |
| user | `ahmedkhatib` | Phase 4 (`useradd`), Phase 7 (`chown`) |

## Decisions

- **Wipe the whole disk.** Nothing is shared with another OS. Back up first.
- **Three partitions:** a 1 GiB ESP at `/efi`, the Btrfs root, and an ext4 `/games` outside the snapshots (Proton prefixes gain nothing from copy-on-write).
- **`/boot` lives inside `@`**, not on the ESP, so a Timeshift rollback brings back the kernel that matches its modules.
- **Subvolumes:** `@` (/), `@home`, `@log`, `@cache` (/var/cache, includes pacman's cache), `@docker`, `@libvirt` (VM images, no copy-on-write). Only `@` is snapshotted, so rollbacks don't erase logs or grow with Docker layers and VM disks. No `@snapshots`: Timeshift's Btrfs mode keeps its own.
- **Timeshift, not Snapper:** restoring from a GRUB snapshot entry is simple, and Snapper's rollback on a flat layout is fiddly. `sysupdate` snapshots before risky upgrades ([ADR 0028](../docs/adr/0028-one-upgrade-path.md)).
- **zram only**, no swap partition, so no hibernation. **One kernel** (`linux`); snapshots are the fallback.
- **No display manager:** tty1 logs in by itself and the lock screen is the login ([ADR 0004](../docs/adr/0004-no-display-manager.md)).
- **No disk encryption.** If you want LUKS, decide before Phase 2: it changes the initramfs hooks and the kernel line.

## Phase 0: Pre-flight

- Back up what you need: everything on the disk is destroyed in Phase 2.
- Secure Boot **off** in the firmware for the install (the ISO and the new GRUB
  aren't signed by your keys). It goes back on afterwards with your own keys:
  [docs/SECURE-BOOT.md](../docs/SECURE-BOOT.md).
- The repo ([github.com/ahmeddkhatib/dotfiles](https://github.com/ahmeddkhatib/dotfiles))
  is fetched in Phase 3 (package lists only) and cloned in Phase 5.

## Phase 1: Live ISO (network and clock)

```sh
cat /sys/firmware/efi/fw_platform_size
```

Check: `64` (a 64-bit UEFI boot).

```sh
iwctl device list
iwctl station wlan0 scan
iwctl station wlan0 get-networks
iwctl station wlan0 connect 'Network Name'
ping -c 5 archlinux.org
timedatectl set-ntp true
```

`connect` prompts for the passphrase. Check: `ping` gets replies.

## Phase 2: Partition, format, subvolumes

```sh
DISK=/dev/nvme0n1
lsblk -f $DISK
```

Check: this is the right disk. **No undo from here:** the next block destroys it.

```sh
sgdisk --zap-all $DISK
sgdisk -n1:0:+1G -t1:ef00 -c1:ESP $DISK
sgdisk -n2:0:-500G -t2:8300 -c2:archroot $DISK
sgdisk -n3:0:0 -t3:8300 -c3:games $DISK
partprobe $DISK
mkfs.fat -F32 -n ESP ${DISK}p1
mkfs.btrfs -f -L archroot ${DISK}p2
mkfs.ext4 -L games -m 0 ${DISK}p3
```

Create the subvolumes:

```sh
mount ${DISK}p2 /mnt
for sv in @ @home @log @cache @docker @libvirt; do btrfs subvolume create /mnt/$sv; done
umount /mnt
```

Mount everything, with the same options on every subvolume:

```sh
o=noatime,compress=zstd:1
mount -o $o,subvol=@ ${DISK}p2 /mnt
mkdir -p /mnt/efi /mnt/home /mnt/games /mnt/var/log /mnt/var/cache /mnt/var/lib/docker /mnt/var/lib/libvirt/images
mount -o $o,subvol=@home ${DISK}p2 /mnt/home
mount -o $o,subvol=@log ${DISK}p2 /mnt/var/log
mount -o $o,subvol=@cache ${DISK}p2 /mnt/var/cache
mount -o $o,subvol=@docker ${DISK}p2 /mnt/var/lib/docker
mount -o $o,subvol=@libvirt ${DISK}p2 /mnt/var/lib/libvirt/images
mount ${DISK}p1 /mnt/efi
mount ${DISK}p3 /mnt/games
chattr +C /mnt/var/lib/libvirt/images
findmnt -R /mnt
```

Check: `findmnt` shows six Btrfs mounts, `/efi` and `/games`. `chattr +C` makes
future VM images no-CoW; it only works while the directory is empty.

## Phase 3: Install the base, generate fstab

The pacstrap set is `packages/base.lst` plus the CPU's microcode list, read
from the repo so it is defined in one place:

```sh
R=https://raw.githubusercontent.com/ahmeddkhatib/dotfiles/main/packages
CPU=intel   # amd on an AMD CPU
curl -fsSL $R/base.lst $R/hw/cpu-$CPU.lst | awk '!/^[[:space:]]*#/ && NF {print $1}' > /root/pacstrap.lst
cat /root/pacstrap.lst   # 18 names: base.lst (17) + the microcode
pacstrap -K /mnt $(cat /root/pacstrap.lst)
genfstab -U /mnt >> /mnt/etc/fstab
sed -i -e 's/subvolid=[0-9]*,//' -e 's/fmask=0022,dmask=0022/fmask=0077,dmask=0077/' /mnt/etc/fstab
cat /mnt/etc/fstab
```

Check: no `subvolid=` left, six Btrfs lines with identical options, `/efi` as
vfat and `/games` as ext4. GPU drivers, firmware extras and man pages come in
Phase 5 from the profile's lists. `linux-headers` is left out (only DKMS needs it).

## Phase 4: Configure inside the chroot

Only what the first boot needs. Everything else in `/etc` comes from the repo
in Phase 6 (`system/apply`), so it is written in one place.

```sh
arch-chroot /mnt
```

Time, locale, identity:

```sh
ln -sf /usr/share/zoneinfo/Africa/Cairo /etc/localtime
hwclock --systohc
sed -i -e 's/^#en_US.UTF-8/en_US.UTF-8/' -e 's/^#ar_EG.UTF-8/ar_EG.UTF-8/' /etc/locale.gen
locale-gen
echo 'LANG=en_US.UTF-8' > /etc/locale.conf
echo 'KEYMAP=us' > /etc/vconsole.conf
echo 'Anubis' > /etc/hostname
```

Check: `locale-gen` prints both locales. (`/etc/locale.gen` is also tracked in
`system/common`; Phase 6 shows any difference.)

pacman: colour, parallel downloads, and `[multilib]` (Steam's 32-bit
libraries), needed before Phase 5 installs the lists. The tracked
`system/common/etc/pacman.conf` replaces the file in Phase 6.

```sh
sed -i -e 's/^#Color/Color/' -e 's/^#ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf
sed -i '/^#[[]multilib[]]/,+1 s/^#//' /etc/pacman.conf
pacman -Syu
```

Check: `pacman -Syu` lists `multilib` among the synchronised databases.

Users and sudo (the sudoers file stays local: `system/README.md`):

```sh
passwd
useradd -m -G wheel -s /bin/zsh ahmedkhatib
passwd ahmedkhatib
echo '%wheel ALL=(ALL:ALL) ALL' > /etc/sudoers.d/10-wheel
chmod 440 /etc/sudoers.d/10-wheel
visudo -c
```

Check: `visudo -c` says every file is `parsed OK`.

Bootloader. The initramfs pacstrap built with the stock hooks boots as is; the
Anubis hooks and kernel line come in Phase 6.

```sh
grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=GRUB --modules="tpm" --disable-shim-lock --recheck
grub-install --target=x86_64-efi --efi-directory=/efi --removable --modules="tpm" --disable-shim-lock
grub-mkconfig -o /boot/grub/grub.cfg
grep -m1 rootflags /boot/grub/grub.cfg
efibootmgr -v
ls /efi/EFI/GRUB /efi/EFI/BOOT
```

Check all three before rebooting: the `grep` shows `rootflags=subvol=@`,
`efibootmgr -v` lists a `GRUB` entry, and both `grubx64.efi` (in
`/efi/EFI/GRUB`) and `BOOTX64.EFI` (in `/efi/EFI/BOOT`) exist.

Why twice: some firmware, the Z16's included, silently drops the boot entry
the first command creates and goes straight to setup. The `--removable` copy
sits at the fallback path every UEFI firmware checks, so boot works either way.
`--modules="tpm" --disable-shim-lock` build GRUB for Secure Boot with your own
keys and no shim; with Secure Boot off they change nothing.

Services:

```sh
systemctl enable NetworkManager systemd-timesyncd reflector.timer cronie 'btrfs-scrub@-.timer'
```

Check: each prints a `Created symlink` line.

```sh
exit
umount -R /mnt
reboot
```

Pull the USB, boot Arch from GRUB, and log in as your user on tty1.

## Phase 5: Profile and packages

Network, and a stale firmware entry if any:

```sh
nmcli --ask device wifi connect 'Network Name'
ping -c 5 archlinux.org
efibootmgr
```

If `efibootmgr` lists an old "Windows Boot Manager", remove it:
`sudo efibootmgr -b <number> -B`.

paru, the AUR helper (the binary package avoids a Rust toolchain):

```sh
touch ~/.zshrc            # stops zsh's first-run wizard; removed in Phase 7
git clone https://aur.archlinux.org/paru-bin.git
cd paru-bin && makepkg -si && cd .. && rm -rf paru-bin
```

Check: `paru --version` prints a version.

**The profile.** `chezmoi init` clones the repo and asks once:
hardware overlay (`generic`, or `z16` on the MSI Creator Z16), GPU, CPU,
laptop, and the optional groups (dev, gaming, Odoo). CPU and laptop default to
what it detects. Nothing in `$HOME` changes yet. What each answer adds:
[packages/README.md](../packages/README.md),
[ADR 0012](../docs/adr/0012-optional-groups.md).

```sh
sudo pacman -S --needed chezmoi
chezmoi init https://github.com/ahmeddkhatib/dotfiles.git
chezmoi execute-template '{{ .hardware }} {{ .gpu }} {{ .cpu }} laptop={{ .laptop }} dev={{ .dev }} gaming={{ .gaming }} odoo={{ .work_odoo }}'
```

Check: the answers are what you meant. Change them with `chezmoi init --prompt`
(a plain re-init keeps the old answers).

The same without questions, per profile (each line rehearsed with
`--promptDefaults`; dev and gaming default to yes, Odoo to no; the package
count is the number of list lines):

```sh
# MSI Creator Z16, 121 packages (z16, hybrid-intel-nvidia, intel, laptop, dev, gaming, Odoo)
chezmoi init --promptDefaults --promptChoice 'Hardware overlay=z16' --promptChoice 'GPU=hybrid-intel-nvidia' --promptBool 'Laptop=true' --promptBool 'Odoo work setup=true' https://github.com/ahmeddkhatib/dotfiles.git
# Intel desktop, 111
chezmoi init --promptDefaults --promptChoice 'GPU=intel' --promptBool 'Laptop=false' https://github.com/ahmeddkhatib/dotfiles.git
# AMD desktop, 110
chezmoi init --promptDefaults --promptChoice 'GPU=amd' --promptChoice 'CPU vendor=amd' --promptBool 'Laptop=false' https://github.com/ahmeddkhatib/dotfiles.git
# NVIDIA desktop (Turing or newer), 109
chezmoi init --promptDefaults --promptChoice 'GPU=nvidia' --promptBool 'Laptop=false' https://github.com/ahmeddkhatib/dotfiles.git
# Intel + NVIDIA laptop, 118
chezmoi init --promptDefaults --promptChoice 'GPU=hybrid-intel-nvidia' --promptBool 'Laptop=true' https://github.com/ahmeddkhatib/dotfiles.git
```

**The packages**, from the lists the profile selects:

```sh
~/.local/share/chezmoi/packages/lists     # which list files this profile gets
~/.local/share/chezmoi/packages/lists | xargs cat | awk '!/^[[:space:]]*#/ && NF {print $1}' | paru -S --needed -
```

Check: `paru` finishes without errors, and the audit is empty in the left column:
`comm -23 <(~/.local/share/chezmoi/packages/lists | xargs awk '!/^[[:space:]]*#/ && NF {print $1}' | sort -u) <(pacman -Qqe | sort)`
prints nothing.

Start tracking `/etc` now (etckeeper is in `core.lst`), so every later change
is recorded. This history stays local: `/etc` can hold secrets.

```sh
sudo etckeeper init
sudo etckeeper commit 'baseline'
```

**Hybrid Intel + NVIDIA only:** stable GPU names (the card numbers swap between
boots, and `AQ_DRM_DEVICES` points at these names):

```sh
~/.local/share/chezmoi/install/first-launch.sh
```

Check: the script prints `OK:` for `intel-igpu` and `nvidia-dgpu` (and their
`-render` links). Undo: `sudo rm /etc/udev/rules.d/10-gpu-names.rules && sudo udevadm control --reload`.

Reboot so the GPU drivers load: `reboot`. You still land on a tty login.

## Phase 6: The /etc layer and snapshots

`system/apply` installs the repo's `/etc` files for this profile:
`system/common` on every machine, plus `system/hosts/z16` on the Z16
([system/README.md](../system/README.md),
[ADR 0013](../docs/adr/0013-etc-layer-in-system.md)). First look, then install:

```sh
cd ~/.local/share/chezmoi
system/apply              # dry run: a diff per file that differs
system/apply --install    # y/N per file; sudo install; prints the follow-ups
```

The follow-ups are printed once at the end and never run for you. Run each.
On a fresh install they are (the list depends on the profile):

```sh
sudo systemctl daemon-reload
sudo locale-gen
sudo sysctl --system
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
sudo systemctl enable fstrim.timer
# z16: sudo systemctl enable gpu-off.service; sudo systemctl mask systemd-rfkill.service systemd-rfkill.socket
```

Laptops also enable TLP (the last line of `packages/hw/laptop.lst`):
`sudo systemctl enable --now tlp.service tlp-pd.service`.

Check: `system/apply` now ends with `… identical, 0 differ` and exits 0, and
`sudo grep -c grub-btrfs-overlayfs /etc/mkinitcpio.conf.d/10-anubis.conf` prints 1.
Record it: `sudo etckeeper commit 'system/apply: Anubis /etc layer'`.
Undo one file: `sudo mv /etc/<file>.anubis-bak /etc/<file>` (or `sudo rm` a new
one); each repo file's `#: Undo:` line says what else to run.

Now in place (among others): tty1 autologin, zram swap (from the next boot),
the 2 s GRUB menu, the initramfs hooks with the snapshot overlay, and
grub-btrfsd watching Timeshift's snapshot folder. **Don't reboot yet:** with
autologin and no dotfiles, tty1 would open a plain shell. Phase 7 first.

First snapshot, then the snapshot menu:

```sh
sudo timeshift --list-devices
sudo timeshift --create --comments 'Anubis Rises'
sudo systemctl enable --now grub-btrfsd
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

Check: `sudo timeshift --list` shows the snapshot, and `grub-mkconfig` prints
`Found snapshot: …` and `Found 1 snapshot(s)` (grub-btrfs). Undo: `sudo timeshift --delete --snapshot '<name>'`.

Set a schedule once the desktop is up: `sudo timeshift-launcher` (for example
daily 3, weekly 2, the rest 0). Leave "include @home" off: home is covered by
the repo and your own backups.

## Phase 7: Dotfiles and the first login

Review, then apply. `chezmoi diff` shows every file it will write:

```sh
chezmoi diff | less
chezmoi apply
rm -f ~/.zshrc            # the Phase 5 placeholder; zsh now reads ~/.config/zsh
xdg-user-dirs-update
sudo systemctl enable --now bluetooth
```

`chezmoi apply` also enables the user services (waybar, mako, hypridle,
hyprsunset, cliphist, the polkit agent, ssh-agent, crash notifications, and
battery-notify on laptops). Check: `chezmoi diff` prints nothing.

**Wallpapers.** Each theme reads `~/Pictures/Wallpapers/<theme id>/`, and an
empty folder means a black screen. The repo ships no images: this fetches HyDE's
sets for the three themes from their own repository
([ADR 0017](../docs/adr/0017-wallpapers-from-hyde-themes.md)):

```sh
mkdir -p ~/Pictures/Wallpapers && cd ~/Pictures/Wallpapers
t=$(mktemp -d)
fetch() {  # theme id, hyde-themes branch, folder inside the branch
  git clone -q --depth 1 -b "$2" https://github.com/HyDE-Project/hyde-themes.git "$t/$1" &&
    mkdir -p "$1" && cp -n "$t/$1/Configs/.config/hyde/themes/$3/"* "$1/"
}
fetch catppuccin-mocha Catppuccin-Mocha "Catppuccin Mocha/wallpapers"
fetch tokyo-night      Tokyo-Night      "Tokyo Night/wallpapers"
fetch nordic-blue      Nordic-Blue      "Nordic Blue/walls"
rm -rf "$t"
```

Check: `ls ~/Pictures/Wallpapers/*/ | head` lists images in each folder. If a
fetch fails (HyDE moved things), put any image in that folder instead. Add your
own any time: `SUPER+Shift+W` lists whatever the current theme's folder holds.
Undo: delete the folders.

**First login.** Reboot. tty1 logs in by itself, uwsm starts Hyprland, and the
lock screen appears: type your password.

```sh
reboot
```

Then, in a terminal (`SUPER+Return`):

```sh
hyprctl configerrors          # expect no output
systemctl --user --failed     # expect 0 units
```

Pick a theme with `SUPER+Shift+T`, even Mocha: the first run sets GTK's
light/dark and the first wallpaper. `SUPER+Shift+W` then picks wallpapers inside it.

**If the screen keeps returning to a login on tty1** (Hyprland can't start):
Ctrl+Alt+F2, log in, and follow [RUNBOOK, Recovery](../docs/RUNBOOK.md#hyprland-wont-start-login-loop).

The games partition (if you made one): make it yours and add a Steam library on it.

```sh
sudo chown ahmedkhatib:ahmedkhatib /games
mkdir /games/SteamLibrary
```

Then add `/games/SteamLibrary` in Steam under Settings → Storage.

Next: the fresh-machine checklist in [docs/RUNBOOK.md](../docs/RUNBOOK.md#fresh-machine-in-order).
Later, for VMs: `sudo pacman -S qemu-desktop libvirt virt-manager`; the images
directory is already no-CoW and out of the snapshots.

## Verification checklist

```sh
findmnt -t btrfs,vfat,ext4
sudo btrfs subvolume list /
swapon --show
systemctl --failed
sudo timeshift --list
~/.local/share/chezmoi/system/apply
chezmoi diff
```

Expect six Btrfs mounts, six subvolumes, one zram swap device, no failed
units, at least one snapshot, `0 differ`, and an empty `chezmoi diff`.

## If boot breaks

First try a snapshot from the GRUB menu, or the escapes in
[RUNBOOK, Recovery](../docs/RUNBOOK.md#recovery). Otherwise boot the Arch ISO
(Secure Boot off) and chroot:

```sh
mount -o subvol=@ /dev/nvme0n1p2 /mnt
mount /dev/nvme0n1p1 /mnt/efi
arch-chroot /mnt
```

From there fix configs, rebuild with `mkinitcpio -P`, and re-run
`grub-mkconfig -o /boot/grub/grub.cfg`. With Secure Boot in use, after any
`grub-install` or kernel rebuild here run `sbctl sign-all` and `sbctl verify`
(all ✓) before turning it back on.

**Firmware goes straight to setup, no GRUB entry.** From the same chroot repeat
the two `grub-install` lines from Phase 4, then `efibootmgr -v`. If there is
still no `GRUB` entry, create one:

```sh
efibootmgr --create --disk /dev/nvme0n1 --part 1 --loader '\EFI\GRUB\grubx64.efi' --label 'GRUB'
```
