# 新しいホスト（desktop / server 等）を追加する際に hosts/<hostname>/ へコピーして使用してください
{ config, pkgs, ... }:

{
  imports = [
    ../../modules/home-common.nix # 全ホスト共通の CLI・エディタ設定
    # ../../modules/home-desktop.nix # デスクトップ（GUI）環境で WezTerm 等を使う場合はコメント解除
  ];

  # ユーザー名・ホームディレクトリ・stateVersion は環境に合わせて変更してください
  home.username = "nixos";
  home.homeDirectory = "/home/nixos";
  home.stateVersion = "26.05";

  # このホスト固有で追加したいパッケージがあれば記載
  home.packages = with pkgs; [
  ];
}
