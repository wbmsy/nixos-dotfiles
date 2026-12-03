{ config, pkgs, lib, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/.dotfiles/dotfiles";
  linkDotfile = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
in
{
  # GUI / デスクトップ環境向けのパッケージ（WSL や headless server では読み込まない）
  home.packages = with pkgs; [
    wezterm
    nerd-fonts.fira-code
  ];

  # WezTerm 等からフォントを認識できるよう fontconfig を有効化
  fonts.fontconfig.enable = true;

  # デスクトップ固有の dotfiles をリンク（ディレクトリ単位でリンクし keybinds.lua 等の分割にも対応）
  xdg.configFile = {
    "wezterm".source = lib.mkDefault (linkDotfile "desktop/wezterm");
  };
}
