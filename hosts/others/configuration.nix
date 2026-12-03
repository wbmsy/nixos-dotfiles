# 新しいホスト（desktop / server 等）を追加する際に hosts/<hostname>/ へコピーして使用してください
{ config, lib, pkgs, ... }:

{
  # ホスト名・ネットワーク等の設定は必要に応じて追記
  # networking.hostName = "<hostname>";

  # Home Manager の設定（ユーザー名は環境に合わせて変更してください）
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.nixos = import ./home.nix;

  # 初回セットアップ時のバージョン（環境に合わせて設定し、以降は固定値として保持）
  system.stateVersion = "26.05";
}
