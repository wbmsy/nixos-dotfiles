-- Insert モード中でもリアルタイムに診断（エラー・警告）を更新表示する
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        update_in_insert = true,
      },
    },
  },
}
