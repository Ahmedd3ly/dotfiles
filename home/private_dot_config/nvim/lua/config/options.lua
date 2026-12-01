-- █▀█ █▀█ ▀█▀ █ █▀█ █▄░█ █▀
-- █▄█ █▀▀ ░█░ █ █▄█ █░▀█ ▄█
--
-- Why: our options on top of LazyVim's (lazyvim/config/options.lua), loaded
-- before lazy.nvim starts.

-- No remote plugins: skip provider probing (cleaner health, faster start).
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
