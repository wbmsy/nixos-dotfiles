-- NixOS 環境（/etc/NIXOS が存在）では Mason の FHS バイナリが動作しないため無効化し、
-- LSP / フォーマッタ等は Nix (home.packages 等) で提供する。
-- 他 OS へそのまま移行した場合は空テーブルを返し、標準の Mason が有効になる。
if (vim.uv or vim.loop).fs_stat("/etc/NIXOS") == nil then
  return {}
end

return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
}
