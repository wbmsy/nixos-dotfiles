{ config, pkgs, lib, ... }:

let
  # mkOutOfStoreSymlink でリポジトリ内の実体ファイルへ直接シンボリックリンクを張る
  dotfilesDir = "${config.home.homeDirectory}/.dotfiles/dotfiles";
  linkDotfile = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
in
{
  # 共通で入れたいツール（設定は dotfiles/common/ 側でネイティブ形式管理）
  home.packages = with pkgs; [
    git
    starship
    direnv
    nix-direnv
    neovim

    # LazyVim 必須・推奨ツール
    ripgrep
    fd
    fzf
    lazygit
    tree-sitter
    curl
    gnumake
    unzip

    # NixOS 上で Mason 無効時に使用する基本 LSP / フォーマッタ
    lua-language-server
    stylua
    clang-tools
  ];

  # 各アプリケーションの設定ファイルをリンク（ホスト側の home.nix から上書き可能）
  home.file.".zshrc".source = lib.mkDefault (linkDotfile "common/zsh/.zshrc");

  xdg.configFile = {
    "git".source = lib.mkDefault (linkDotfile "common/git");
    "starship.toml".source = lib.mkDefault (linkDotfile "common/starship/starship.toml");
    "direnv".source = lib.mkDefault (linkDotfile "common/direnv");
    "nvim".source = lib.mkDefault (linkDotfile "common/nvim");
  };

  programs.home-manager.enable = true;

  programs.antigravity-cli.enable = true;

  programs.gcc.enable = true;
}
