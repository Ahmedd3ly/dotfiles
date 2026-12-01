-- ▀█▀ █▀▀ █▀█ █▀▄▀█ █ █▄░█ ▄▀█ █░░
-- ░█░ ██▄ █▀▄ █░▀░█ █ █░▀█ █▀█ █▄▄
--
-- Why: in the terminal, Ctrl+H/J/K/L go to the shell (backspace, newline,
-- kill-line, clear), not to LazyVim's window navigation.

return {
  {
    "folke/snacks.nvim",
    opts = {
      terminal = {
        win = {
          keys = { nav_h = false, nav_j = false, nav_k = false, nav_l = false },
        },
      },
    },
  },
}
