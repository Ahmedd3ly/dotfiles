-- █▀▄▀█ ▄▀█ █▀█ █▄▀ █▀▄ █▀█ █░█░█ █▄░█
-- █░▀░█ █▀█ █▀▄ █░█ █▄▀ █▄█ ▀▄▀▄▀ █░▀█
--
-- Why: Markdown renders in the editor; the browser preview is off.

return {
  { "iamcco/markdown-preview.nvim", enabled = false },
  { "MeanderingProgrammer/render-markdown.nvim", opts = { latex = { enabled = false } } },
}
