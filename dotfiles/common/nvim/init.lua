-- 未使用プロバイダの無効化（checkhealth の警告抑制・起動高速化）
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
