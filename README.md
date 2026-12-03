# dotfiles (NixOS + Flakes + Home Manager)

NixOS（Nix Flakes / Home Manager / NixOS-WSL）によるシステム設定およびユーザー環境を宣言的に管理するためのリポジトリです。  
設定ファイル群を `~/.dotfiles` に配置し、`/etc/nixos` に依存せず Flake ベースで運用する構成になっています。

---

## 目次

- [概要](#概要)
- [ディレクトリ構成](#ディレクトリ構成)
- [初回セットアップ](#初回セットアップ)
- [日常の運用方法](#日常の運用方法)
  - [設定の変更と反映](#設定の変更と反映)
  - [新規ファイル追加時の注意点（Git 追跡）](#新規ファイル追加時の注意点git-追跡)
  - [設定・パッケージの追加場所](#設定パッケージの追加場所)
  - [一時的にパッケージを試す](#一時的にパッケージを試す)
- [アップデート運用](#アップデート運用)
- [ロールバックと世代管理・GC](#ロールバックと世代管理gc)
- [新しいホスト（WSL 以外）の追加方法](#新しいホストwsl-以外の追加方法)
- [トラブルシューティング・Tips](#トラブルシューティングtips)
- [ライセンス](#ライセンス)

---

## 概要

### 主な構成要素（`flake.nix`）

| Input | 参照先 | 用途 |
| :--- | :--- | :--- |
| `nixpkgs` | `github:NixOS/nixpkgs/nixpkgs-unstable` | パッケージリポジトリ（Rolling / Unstable） |
| `nixos-wsl` | `github:nix-community/NixOS-WSL/main` | NixOS-WSL 公式モジュール |
| `home-manager` | `github:nix-community/home-manager` | ユーザー環境・ドットファイル管理（`nixpkgs` に追従） |

### 組み込み済みの共通設定

- **Nix / Flakes** (`modules/common.nix`)
  - `nix-command` / `flakes` を有効化
  - `auto-optimise-store = true` によるストアの自動重複排除
  - 週1回の自動ガベージコレクション（7日以上前の古い世代を削除）
  - Unfree パッケージの許可 (`nixpkgs.config.allowUnfree = true`)
- **システム基本設定** (`modules/common.nix`, `hosts/wsl/configuration.nix`)
  - タイムゾーン: `Asia/Tokyo` / ロケール: `en_US.UTF-8`
  - デフォルトシェル: `zsh`
  - Home Manager を NixOS モジュールとして統合（`useGlobalPkgs = true`, `useUserPackages = true`）
  - WSL 設定: デフォルトユーザー `nixos`、Windows 側 `PATH` の取り込み有効 (`wsl.interop.includePath = true`)
- **共通ユーザーツール** (`modules/home-common.nix`, `dotfiles/common/`)
  - `git`, `direnv` (`nix-direnv`), `neovim`, `antigravity-cli`, `gcc`, `home-manager`
  - アプリケーションの設定ファイルは `dotfiles/common/` 以下に各アプリ本来の形式で配置し、`mkOutOfStoreSymlink` によって `~/.zshrc` や `~/.config/...` へ直接シンボリックリンクされます

---

## ディレクトリ構成

```text
~/.dotfiles/
├── .github/
│   └── workflows/
│       └── check.yml                   # GitHub Actions による Flake 評価チェック
├── .gitignore                          # Git 追跡除外設定（result 等）
├── AGENTS.md                           # AI エージェント向けの構成ガイド・運用ルール
├── LICENSE                             # ライセンス（MIT）
├── README.md                           # 本ドキュメント
├── flake.nix                           # Flake のエントリポイント（inputs / nixosConfigurations）
├── flake.lock                          # 依存関係のロックファイル（再現性担保）
├── dotfiles/
│   └── common/                         # 全ホスト共通のネイティブ設定ファイル群
│       ├── direnv/direnvrc
│       ├── git/config
│       ├── nvim/
│       │   ├── .gitignore
│       │   ├── .neoconf.json
│       │   ├── LICENSE
│       │   ├── README.md
│       │   ├── init.lua
│       │   ├── lazy-lock.json
│       │   ├── lazyvim.json
│       │   ├── stylua.toml
│       │   └── lua/
│       │       ├── config/
│       │       │   ├── autocmds.lua
│       │       │   ├── keymaps.lua
│       │       │   ├── lazy.lua
│       │       │   └── options.lua
│       │       └── plugins/
│       │           ├── colorscheme.lua
│       │           ├── example.lua
│       │           ├── lsp.lua
│       │           ├── nix.lua
│       │           └── snacks.lua
│       ├── starship/starship.toml
│       └── zsh/.zshrc
│   └── desktop/                        # デスクトップ（GUI）ホスト専用の dotfiles
│       └── wezterm/
│           └── wezterm.lua
├── modules/
│   ├── common.nix                      # 全ホスト共通の NixOS システム設定
│   ├── home-common.nix                 # 全ホスト共通の Home Manager 設定（CLI パッケージ & リンク定義）
│   └── home-desktop.nix                # デスクトップ（GUI）向け Home Manager 設定（WezTerm & フォント）
└── hosts/
    ├── wsl/
    │   ├── configuration.nix           # WSL 環境固有のシステム設定・HM ユーザー紐付け
    │   └── home.nix                    # WSL 環境固有の Home Manager 設定
    └── others/                         # WSL 以外の環境（desktop / server 等）向けのコピー用雛形
        ├── configuration.nix
        ├── hardware-configuration.nix
        └── home.nix
```

---

## 初回セットアップ

新しい NixOS（または NixOS-WSL）環境で `~/.dotfiles` を配置して適用する手順です。

### 1. リポジトリの取得

```bash
git clone https://github.com/wbmsy/nixos-dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

### 2. 初回ビルドと適用

初回適用時はシステムの Flakes 設定がまだ有効化されていない場合があるため、`--extra-experimental-features` を付けて実行します。

```bash
sudo nixos-rebuild switch --flake ~/.dotfiles#wsl \
  --extra-experimental-features "nix-command flakes"
```

> **Note**  
> 本構成では `~/.dotfiles` 内の Flake を直接参照してビルドするため、`/etc/nixos/configuration.nix` の編集やシンボリックリンクの作成は不要です。

### 3. 環境の反映（WSL の場合）

デフォルトシェルの切り替えや環境変数を確実に反映させるため、必要に応じて一度ログアウトするか、Windows 側の PowerShell 等から WSL を再起動します。

```powershell
wsl --shutdown
```

---

## 日常の運用方法

### 設定の変更と反映

Home Manager を NixOS モジュールとして統合しているため、システム設定（`*.nix`）とユーザー設定（`home*.nix`）のどちらも **`nixos-rebuild` のみで一括反映**されます（個別に `home-manager switch` を実行する必要はありません）。

```bash
# ~/.dotfiles 内で実行する場合
sudo nixos-rebuild switch --flake .#wsl

# 任意のディレクトリから実行する場合
sudo nixos-rebuild switch --flake ~/.dotfiles#wsl
```

用途に応じたサブコマンドの使い分け：

| コマンド | 動作 | 使いどころ |
| :--- | :--- | :--- |
| `sudo nixos-rebuild switch --flake ~/.dotfiles#wsl` | ビルドし、即座に切り替え、ブートエントリに登録 | 通常の変更適用 |
| `sudo nixos-rebuild test --flake ~/.dotfiles#wsl` | ビルドして一時的に切り替え（再起動すると元に戻る） | 危険な変更の動作確認 |
| `sudo nixos-rebuild boot --flake ~/.dotfiles#wsl` | ビルドして次回起動時の世代として登録（即時切替なし） | カーネル更新など再起動前提の適用 |
| `sudo nixos-rebuild build --flake ~/.dotfiles#wsl` | ビルドのみ行い、システムには適用しない | ビルドエラーがないかの事前確認 |
| `nixos-rebuild dry-build --flake ~/.dotfiles#wsl` | 実際にビルド・取得される内容を確認 | 変更影響の確認 |

Flake 全体の構成確認には以下も利用できます。

```bash
nix flake show ~/.dotfiles
```

### 新規ファイル追加時の注意点（Git 追跡）

Nix Flakes は Git リポジトリ内では **Git に追跡（ステージングまたはコミット）されたファイルのみ** を評価対象とします。  
新しく `.nix` ファイルを追加した直後は、必ず `git add` を行ってから `nixos-rebuild` を実行してください。

```bash
git add path/to/new-file.nix
sudo nixos-rebuild switch --flake ~/.dotfiles#wsl
```

### 設定・パッケージの追加場所

| 追加・変更したい内容 | 編集するファイル |
| :--- | :--- |
| 全環境共通のアプリ設定（`.zshrc`, `init.lua` 等） | `dotfiles/common/` 配下の各設定ファイル（即時反映） |
| 全環境共通のパッケージ追加・リンク先の追加 | `modules/home-common.nix` |
| WSL 環境固有のユーザー向けツール・設定 | `hosts/wsl/home.nix`（必要なら `dotfiles/wsl/` を併用） |
| 全環境共通の OS / Nix / サービス設定 | `modules/common.nix` |
| WSL 環境固有の OS 設定・ユーザー定義 | `hosts/wsl/configuration.nix` |

変更の反映と検証が完了したら、設定変更を Git にコミットしておきます。

### 一時的にパッケージを試す

設定ファイルに永続追加せず、一時的にツールを使いたい場合は `nix shell` や `nix run` を使用します。

```bash
# 一時的なシェルでコマンドを利用する
nix shell nixpkgs#jq nixpkgs#ripgrep

# コマンドを1回だけ実行する
nix run nixpkgs#fastfetch
```

---

## アップデート運用

### 全入力（`nixpkgs`, `nixos-wsl`, `home-manager`）を更新する

```bash
cd ~/.dotfiles
nix flake update
sudo nixos-rebuild switch --flake .#wsl
```

> **Warning**  
> `nix flake update` には **`sudo` を付けないでください**。`sudo nix flake update` を実行すると `flake.lock` の所有者が `root:root` になり、一般ユーザーから編集・更新できなくなります。  
> `nix flake update` は一般ユーザーで実行し、`nixos-rebuild` のみ `sudo` で実行するのが推奨手順です。

### 特定の Input のみを更新する

```bash
cd ~/.dotfiles

# 例: nixpkgs のみ更新
nix flake update nixpkgs

# 例: home-manager のみ更新
nix flake update home-manager

# 例: nixos-wsl のみ更新
nix flake update nixos-wsl
```

更新して動作確認が完了したら、`flake.lock` をコミットします。これにより、どの時点の状態へも `git checkout` と `nixos-rebuild switch` で完全に復元できます。

---

## ロールバックと世代管理・GC

### 世代の確認

```bash
sudo nix-env --list-generations --profile /nix/var/nix/profiles/system
# または
nixos-rebuild list-generations
```

### ロールバック（前の状態に戻す）

更新後に不具合が発生した場合は、直前の世代に即座に戻せます。

```bash
sudo nixos-rebuild switch --rollback
```

特定の世代番号（例: 世代 `42`）を指定して戻す場合：

```bash
sudo /nix/var/nix/profiles/system-42-link/bin/switch-to-configuration switch
```

### ガベージコレクション（不要データの削除）

`modules/common.nix` により、**毎週自動で7日以上前の世代を削除する GC** と、**重複ファイルのハードリンク化（`auto-optimise-store = true`）** が有効になっています。

ディスク容量を即座に空けたい場合は手動で実行できます。

```bash
# 7日以上前の世代を削除して不要なストアパスを回収
sudo nix-collect-garbage --delete-older-than 7d

# 現在の世代以外をすべて削除（※直前世代へのロールバックができなくなるため注意）
sudo nix-collect-garbage -d

# ストアの手動最適化
nix store optimise
```

---

## 新しいホスト（WSL 以外）の追加方法

本リポジトリには実機や VM などの別環境用に `hosts/others/` と `flake.nix` 内のコメントアウト雛形が用意されています。新しいホスト（例: `desktop` や `others`）を追加する手順は以下のとおりです。

### 1. ホスト用ディレクトリの準備

雛形である `hosts/others/` を目的のホスト名（例: `desktop` や `server`）へコピーします。

```bash
cp -r ~/.dotfiles/hosts/others ~/.dotfiles/hosts/<hostname>
```

対象マシン上でハードウェア設定を生成（または `/etc/nixos/hardware-configuration.nix` をコピー）します。

```bash
nixos-generate-config --show-hardware-config > ~/.dotfiles/hosts/<hostname>/hardware-configuration.nix
```

### 2. `configuration.nix` と `home.nix` の調整

- `hosts/<hostname>/configuration.nix`: ホスト名（`networking.hostName`）、ブートローダー、ネットワーク、Home Manager の紐付け（`home-manager.users.<user>`）、`system.stateVersion` 等を環境に合わせて設定します。
- `hosts/<hostname>/home.nix`: `../../modules/home-common.nix` に加え、**デスクトップ（GUI）環境で WezTerm 等を使う場合のみ `../../modules/home-desktop.nix` のコメントを解除**します（`server` や `wsl` には含めません）。ユーザー名・ホームディレクトリ・`home.stateVersion` も環境に合わせて設定してください。

> **Important**  
> `system.stateVersion` および `home.stateVersion` は「初回インストール時のバージョン」を示す識別子です。一度設定した後は、OS や `nixpkgs` をアップデートしても原則変更しないでください。

### 3. `flake.nix` への登録

`flake.nix` の `outputs.nixosConfigurations` に新しいホストのエントリを追加します（Home Manager を統合する場合は `inputs.home-manager.nixosModules.default` も含めます）。

```nix
<hostname> = inputs.nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  modules = [
    inputs.home-manager.nixosModules.default
    ./modules/common.nix
    ./hosts/<hostname>/configuration.nix
    ./hosts/<hostname>/hardware-configuration.nix
  ];
};
```

### 4. Git へ追加して適用

```bash
git add hosts/<hostname> flake.nix
sudo nixos-rebuild switch --flake ~/.dotfiles#<hostname>
```

---

## トラブルシューティング・Tips

### `error: path '...' does not exist` が出る

新しく作成したファイルが Git に追跡されていないことが原因です。`git status` を確認し、`git add` を行ってから再度 `nixos-rebuild` を実行してください。

### `flake.lock` の権限エラーで更新できない

過去に `sudo nix flake update` などを実行して `flake.lock` の所有者が `root:root` になっている場合は、一般ユーザーに戻してください。

```bash
sudo chown "$(id -u):$(id -g)" ~/.dotfiles/flake.lock
```

### Git での変更管理のコツ

- 設定ファイル（`*.nix`）の変更と `flake.lock` の更新は可能な限り別コミットに分けると、後から問題の切り分けや `git revert` がしやすくなります。
- `hosts/wsl/home.nix` や `modules/home-common.nix` には個人情報やシークレット（API キー、トークン等）を直接記述しないようにしてください。

---

## ライセンス

本リポジトリは [MIT License](LICENSE) の下で公開されています。  
なお、`dotfiles/common/nvim/` 配下の LazyVim スターターテンプレート由来のファイルには [dotfiles/common/nvim/LICENSE](dotfiles/common/nvim/LICENSE)（Apache License 2.0）が適用されます。
