-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- 背景の透過（ON: 端末透過 / OFF: 不透明な暗色背景）を切り替える
Snacks.toggle({
  name = "Transparent Background",
  get = function()
    return require("tokyonight.config").options.transparent == true
  end,
  set = function(state)
    local tn_config = require("tokyonight.config")
    local opts = vim.tbl_deep_extend("force", {}, tn_config.options, {
      transparent = state,
      styles = {
        sidebars = state and "transparent" or "dark",
        floats = state and "transparent" or "dark",
      },
    })
    require("tokyonight").setup(opts)
    vim.cmd.colorscheme("tokyonight-" .. (opts.style or "night"))
  end,
}):map("<leader>ut")
