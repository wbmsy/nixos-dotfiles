{ config, lib, pkgs, ... }:

{
  # WSLの設定
  wsl = {
    enable = true;
    defaultUser = "nixos";
    # Windows側のPATHをそのまま取り込むかどうか
    interop.includePath = true;
  };

  # Home Managerの設定
  home-manager.useGlobalPkgs = true; # システムのpkgsを流用して評価時間を短縮・統一
  home-manager.useUserPackages = true; # パッケージを/etc/profile/per-user/<ユーザー名>に配置
  home-manager.users.nixos = import ./home.nix; # 対象ユーザー名と設定ファイルを指定

  # 初回セットアップ時のバージョン(固定値として保持)
  system.stateVersion = "26.05";
}
