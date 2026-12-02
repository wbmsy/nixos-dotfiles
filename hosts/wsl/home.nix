{ config, pkgs, ... }:

{
  imports = [
    ../../modules/home-common.nix # 共通設定を読み込む
  ];

  home.username = "nixos";
  home.homeDirectory = "/home/nixos";
  home.stateVersion = "26.05";

  # WSLだけで使いたいパッケージや設定があればここに追加
  home.packages = with pkgs; [
    # 必要になったら追記
  ];

  # WSL固有の dotfiles を追加・上書きしたい場合の例:
  # xdg.configFile."app".source =
  #   config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/dotfiles/wsl/app";
}
