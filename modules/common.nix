{ config, lib, pkgs, ... }:

{
  # NIx / Flakes の基本設定
  nix = {
    settings = {
      experimental-features = ["nix-command" "flakes"]; # nix-commandとflakesの有効化
      auto-optimise-store = true; # 重複ファイルを自動リンク化して容量削減
    };
    # 定期的に古い世代をクリーンアップ（週1回、7日以上前の世代を削除）
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  # プロプライエタリなパッケージを許可する
  nixpkgs.config.allowUnfree = true;

  # タイムゾーンとロケールの設定
  time.timeZone = "Asia/Tokyo";
  i18n.defaultLocale = "en_US.UTF-8";
  
  # Zshの有効化
  programs.zsh.enable = true;
  # 全ユーザーのデフォルトシェルをZshにする
  users.defaultUserShell = pkgs.zsh;
}
