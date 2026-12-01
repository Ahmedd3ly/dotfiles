-- █░░ ▄▀█ ▀█ █▄█
-- █▄▄ █▀█ █▄ ░█░
--
-- Why: installs lazy.nvim on first start, then loads LazyVim and lua/plugins.
-- Versions are pinned in lazy-lock.json (tracked). After :Lazy update, run
-- `chezmoi re-add ~/.config/nvim/lazy-lock.json`, or the next apply rolls it back.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "plugins" }, -- ours, loaded after LazyVim's so they can override
  },
  defaults = {
    lazy = false, -- our specs load at startup unless they set ft/cmd/keys
    version = false, -- latest git commit (LazyVim's advice: many tagged releases are old)
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  rocks = { enabled = false },
  checker = { enabled = false, notify = false }, -- no background update checks
  performance = {
    rtp = {
      disabled_plugins = { -- built-ins never used here
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
