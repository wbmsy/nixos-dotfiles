# AGENTS.md

このリポジトリ（`~/.dotfiles`）は、NixOS（Flakes + Home Manager + NixOS-WSL）で OS・パッケージ・dotfiles を宣言的に管理するための構成です。
AI エージェントが毎回 `find` や `ls` でディレクトリ構成を探索せずに作業できるよう、構成・役割・運用ルールを以下にまとめます。

## ディレクトリ構成

```text
~/.dotfiles/
├── .github/
│   └── workflows/
│       └── check.yml                   # GitHub Actions による Flake 評価チェック
├── .gitignore                          # Git 追跡除外設定（result 等）
├── AGENTS.md                           # 本ファイル（AI 向けの構成ガイド・運用ルール）
├── LICENSE                             # リポジトリのライセンス（MIT）
├── README.md                           # 人間向けのセットアップ・運用ドキュメント
├── flake.nix                           # Flake エントリポイント（inputs / nixosConfigurations）
├── flake.lock                          # 依存関係のロックファイル
├── dotfiles/                           # 各アプリ本来の形式で管理するネイティブ設定ファイル
│   └── common/                         # 全ホスト共通の dotfiles
│       ├── direnv/direnvrc             # ~/.config/direnv/direnvrc（nix-direnv 読み込み）
│       ├── git/config                  # ~/.config/git/config
│       ├── nvim/                       # ~/.config/nvim/（LazyVim ベース）
│       │   ├── .gitignore
│       │   ├── .neoconf.json
│       │   ├── LICENSE                 # LazyVim スターターテンプレート由来の Apache-2.0 ライセンス
│       │   ├── README.md               # LazyVim スターターテンプレート由来の README
│       │   ├── init.lua                # Neovim エントリポイント（provider 無効化・lazy 読み込み）
│       │   ├── lazy-lock.json          # LazyVim / lazy.nvim プラグインのロックファイル
│       │   ├── lazyvim.json            # LazyVim extras 等の設定管理ファイル
│       │   ├── stylua.toml             # StyLua フォーマッタ設定
│       │   └── lua/
│       │       ├── config/             # LazyVim 基本設定（options, keymaps, autocmds, lazy）
│       │       └── plugins/            # カスタムプラグイン定義（colorscheme.lua, nix.lua, lsp.lua, snacks.lua 等）
│       ├── starship/starship.toml      # ~/.config/starship.toml
│       └── zsh/.zshrc                  # ~/.zshrc
│   └── desktop/                        # デスクトップ（GUI）ホスト向けの dotfiles（WSL では未使用）
│       └── wezterm/wezterm.lua         # ~/.config/wezterm/wezterm.lua
├── modules/                            # Nix モジュール
│   ├── common.nix                      # OS 共通設定（Nix/Flakes, GC, timezone, zsh 有効化）
│   ├── home-common.nix                 # Home Manager 共通設定（CLI パッケージ・dotfile リンク）
│   └── home-desktop.nix                # Home Manager デスクトップ向け設定（WezTerm・Nerd Font 等）
└── hosts/                              # ホスト（デバイス）固有の設定
    ├── wsl/
    │   ├── configuration.nix           # WSL 固有の OS 設定・HM ユーザー紐付け（nixos）
    │   └── home.nix                    # WSL 固有の Home Manager 設定（home-common のみ読込）
    └── others/                         # WSL 以外のホスト（desktop / server）追加用のコピー雛形
        ├── configuration.nix
        ├── hardware-configuration.nix
        └── home.nix
```

## 編集箇所の早見表

| 目的 | 編集するファイル | 反映方法 |
| :--- | :--- | :--- |
| 既存アプリの設定変更（zsh, git, nvim, starship, direnv, wezterm） | `dotfiles/common/...` または `dotfiles/desktop/...` 配下の該当ファイル | 即時反映（ビルド不要） |
| 共通パッケージの追加 / 新しい dotfile リンクの追加 | `modules/home-common.nix` | `nixos-rebuild switch` |
| 非 WSL（デスクトップ/GUI）向けパッケージ / dotfile リンクの追加 | `modules/home-desktop.nix` | `nixos-rebuild switch` |
| WSL 固有のパッケージ追加 / dotfile 上書き・追加 | `hosts/wsl/home.nix`（実体は `dotfiles/wsl/` 等に配置） | `nixos-rebuild switch` |
| OS 共通設定（Nix 設定、サービス、システムパッケージ等） | `modules/common.nix` | `nixos-rebuild switch` |
| WSL 固有の OS 設定 | `hosts/wsl/configuration.nix` | `nixos-rebuild switch` |
| Flake inputs の追加・ホスト定義の追加 | `flake.nix` | `nixos-rebuild switch` |

## 設計方針とルール

1. **アプリ固有設定はネイティブ dotfiles 側で管理する**
   - `modules/home-common.nix` で `programs.<app>.settings` のような Nix 構文による設定生成は原則使わず、`home.packages` でパッケージを導入し、`dotfiles/common/`（またはホスト別ディレクトリ）のファイルを `mkOutOfStoreSymlink` でリンクする。
   - `modules/home-common.nix` のリンク定義には `lib.mkDefault` を付けているため、ホスト側の `home.nix` で同じパス（例: `xdg.configFile."nvim".source`）を指定すれば上書きできる。
   - `modules/common.nix` の `programs.zsh.enable = true;` は NixOS のログインシェル設定として必要なので残し、ユーザー設定は `dotfiles/common/zsh/.zshrc` で管理する（Home Manager 側の `programs.zsh.enable` は使わない）。

2. **Git 追跡と Flake 評価**
   - Nix Flakes は Git に追跡されているファイルのみを評価対象とするため、新しい `.nix` ファイルを追加した場合は `git add` を行ってからビルドする。
   - 構成やファイルを追加・移動・削除した場合は、本ファイル（`AGENTS.md`）および必要に応じて `README.md` のディレクトリ構成もあわせて更新する。

3. **コマンド運用の注意**
   - ビルド検証のみ行う場合: `nixos-rebuild dry-build --flake ~/.dotfiles#wsl`
   - 適用する場合: `sudo nixos-rebuild switch --flake ~/.dotfiles#wsl`
   - `nix flake update` は `flake.lock` の所有者が `root` になるのを防ぐため、`sudo` を付けずに実行する。
