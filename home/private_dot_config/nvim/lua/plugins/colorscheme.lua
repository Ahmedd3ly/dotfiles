-- █▀▀ █▀█ █░░ █▀█ █▀█ █▀ █▀▀ █░█ █▀▀ █▀▄▀█ █▀▀
-- █▄▄ █▄█ █▄▄ █▄█ █▀▄ ▄█ █▄▄ █▀█ ██▄ █░▀░█ ██▄
--
-- Why: Tokyo Night, transparent over kitty's blur, in the desktop theme's
-- style: palette.json "nvim_style" (moon, night, storm), read once at start
-- through theme-get. Open instances keep theirs until restarted.

local function desktop_style()
  local ok, out = pcall(vim.fn.system, { "theme-get", "nvim_style" })
  out = ok and vim.v.shell_error == 0 and vim.trim(out) or ""
  return (out == "day" or out == "moon" or out == "night" or out == "storm") and out or "moon"
end

local style = desktop_style()
vim.o.background = style == "day" and "light" or "dark"

return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = style,
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
    },
  },
}
