<!--
█▀ █▀▀ █▀▀ █░█ █▀█ █▀▀   █▄▄ █▀█ █▀█ ▀█▀
▄█ ██▄ █▄▄ █▄█ █▀▄ ██▄   █▄█ █▄█ █▄█ ░█░

Why: how Secure Boot is set up with our own keys and no shim, how it stays
signed, and how to get back in when it refuses to boot. Recovery comes first.
-->
# Secure Boot: sbctl, own keys plus Microsoft's, GRUB without shim

The firmware runs only a bootloader and kernel signed by keys we own. sbctl
creates them and signs GRUB and the kernel; pacman and mkinitcpio hooks keep
the signatures current. No shim and no MOK.

## Recovery first

**"Secure Boot Violation", GRUB "bad signature", or a black screen after GRUB.**
Power on, press **Del** for the firmware setup, Security → Secure Boot →
**Disabled**, save, boot as before. The keys stay enrolled; nothing is lost.
Then fix the cause (usually an unsigned file: `sudo sbctl verify`), sign
(`sudo sbctl sign-all`), and turn Secure Boot back on.

**The key store is broken** (enrolment failed, keys lost): in the same menu use
"Restore Factory Keys" (MSI's, which brings back Microsoft's) or reset to Setup
Mode, then repeat the setup from step 3.

**Booting a rescue USB** (Arch ISO, Ventoy): they are not signed with our keys,
so turn Secure Boot off first. After any `grub-install` or kernel rebuild from
the chroot, run `sbctl sign-all` and `sbctl verify` (all ✓) before turning it
back on.

**Booting an old snapshot from GRUB**: grub-btrfs entries boot the kernel stored
in that snapshot. On the Z16, snapshots from before 2026-11-27 16:05 hold an
unsigned kernel: turn Secure Boot off to boot them.

## Why this design

- **Own keys, enrolled with Microsoft's (`-m`).** Some option ROMs are signed by
  Microsoft: on the Z16 the RTX 4070's. Without Microsoft's keys the dGPU, or
  the whole POST, can fail. A Windows USB also keeps booting.
- **GRUB without shim.** GRUB is built with `--disable-shim-lock`, and its `tpm`
  module gives GRUB's lockdown a verifier, so it still loads its own modules,
  theme and fonts.
- **No module signing.** The Arch kernel does not lock down under Secure Boot
  (`CONFIG_LOCK_DOWN_KERNEL_FORCE_NONE=y`, `sig_enforce` = N), so the unsigned
  nvidia-open modules still load. No DKMS signing needed.

## Setup

Secure Boot is off during the install (install/ARCH_INSTALL.md, Phase 0). Do
this once the system boots on its own.

1. Firmware in **Setup Mode** (Secure Boot → reset to Setup Mode or delete all
   keys), Secure Boot still off.
   Check: `sudo sbctl status` shows `Setup Mode: ✗ Enabled`.
2. GRUB without shim, both copies (the second is the fallback path this
   firmware needs), then reboot once with Secure Boot still off to prove GRUB
   alone works:

   ```sh
   sudo grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=GRUB --modules="tpm" --disable-shim-lock --recheck
   sudo grub-install --target=x86_64-efi --efi-directory=/efi --removable --modules="tpm" --disable-shim-lock
   sudo grub-mkconfig -o /boot/grub/grub.cfg
   ```

3. Create and enroll the keys, then sign. `-s` saves each path in sbctl's
   database, so the hooks re-sign it later:

   ```sh
   sudo sbctl create-keys
   sudo sbctl enroll-keys -m
   sudo sbctl sign -s /efi/EFI/GRUB/grubx64.efi
   sudo sbctl sign -s /efi/EFI/BOOT/BOOTX64.EFI
   sudo sbctl sign -s /boot/vmlinuz-linux
   sudo sbctl verify
   ```

   Check: `sbctl verify` marks all three ✓. On the Z16 (AMI firmware)
   `sbctl status` still says Setup Mode enabled until the next reset; the keys
   are written all the same.
4. Reboot into the firmware (`systemctl reboot --firmware-setup`). The Secure
   Boot page shows User mode; set Secure Boot **Enabled**. Never choose
   "Restore Factory/Default Keys" or "Standard" mode here: that replaces our keys.
5. Back up `/var/lib/sbctl/` (the keys) to offline storage: an encrypted stick
   or a password manager. Without it, a wiped root means Secure Boot stays off
   until new keys are enrolled. There is no off-machine backup otherwise
   ([ADR 0026](adr/0026-no-off-machine-backup-yet.md)).

Check: `sbctl status` shows `Setup Mode: ✓ Disabled`, `Secure Boot: ✓ Enabled`,
`Vendor Keys: microsoft`, and `bootctl status | grep 'Secure Boot'` shows
`enabled (user)`. On AC, `nvidia-smi` lists the GPU (the option ROM passed).

Undo: firmware Secure Boot → Disabled (the keys can stay). To get MSI's keys
back, "Restore Factory Keys". Then `sudo pacman -Rns sbctl`.

## Upkeep

Automatic: sbctl ships a pacman hook (`/usr/share/libalpm/hooks/zz-sbctl.hook`),
a mkinitcpio post hook and kernel-install hooks, so a kernel upgrade is re-signed
during the upgrade (pacman prints `Signing EFI binaries...`).

By hand, every time:
- after any manual `grub-install` (a new GRUB, a chroot rescue): `sudo sbctl sign-all`, then `sudo sbctl verify`, before rebooting.

Not installed: Microsoft's revocation list (dbx). Booting doesn't need it;
`fwupdmgr update` can install the current one.

## Files

- [`packages/core.lst`](../packages/core.lst): `sbctl`
- Keys: `/var/lib/sbctl/` (not in the repo; secret)
- GRUB install flags: install/ARCH_INSTALL.md, Phase 4
