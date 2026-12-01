-- █▀▀ ▀▄▀ █▀█ █░░ █▀█ █▀█ █▀▀ █▀█
-- ██▄ █░█ █▀▀ █▄▄ █▄█ █▀▄ ██▄ █▀▄
--
-- Why: no diagnostic markers in the file explorer: odoo-ls reports across
-- whole addon trees, which floods it.

return { { "folke/snacks.nvim", opts = { picker = { sources = { explorer = { diagnostics = false } } } } } }
