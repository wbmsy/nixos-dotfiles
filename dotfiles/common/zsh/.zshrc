# Home Manager のセッション変数が未読み込みなら読み込む（非ログインシェル対策）
if [[ -z "${__HM_ZSH_SESS_VARS_SOURCED-}" && -f "/etc/profiles/per-user/${USER}/etc/profile.d/hm-session-vars.sh" ]]; then
  source "/etc/profiles/per-user/${USER}/etc/profile.d/hm-session-vars.sh"
  export __HM_ZSH_SESS_VARS_SOURCED=1
fi

# デフォルトエディタ
export EDITOR="${EDITOR:-nvim}"
export VISUAL="${VISUAL:-nvim}"

# 履歴設定
HISTSIZE=10000
SAVEHIST=10000
HISTFILE="${HOME}/.zsh_history"
setopt HIST_FCNTL_LOCK HIST_IGNORE_DUPS HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS HIST_SAVE_NO_DUPS SHARE_HISTORY

# 入力・移動の快適化
setopt AUTO_CD            # cd なしでディレクトリ名だけで移動
setopt AUTO_PUSHD         # cd 時にディレクトリスタックへ自動追加
setopt PUSHD_IGNORE_DUPS  # スタック内の重複を無視
setopt INTERACTIVE_COMMENTS
setopt NO_BEEP
setopt NO_FLOW_CONTROL    # Ctrl+S / Ctrl+Q による端末ロックを無効化

# 補完設定（/etc/zshrc で未初期化の場合のみ compinit を実行）
if ! (( $+functions[compdef] )); then
  _zsh_cache_dir="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh"
  mkdir -p "${_zsh_cache_dir}"
  autoload -Uz compinit && compinit -C -d "${_zsh_cache_dir}/zcompdump"
  unset _zsh_cache_dir
fi

# 大文字・小文字を区別しない軽量な補完マッチとメニュー選択
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select

# Emacs 風キーバインドを明示（EDITOR=nvim でも Vi モードにしない）
bindkey -e

# 矢印キーによるプレフィックス履歴検索・Home/End/Delete/Ctrl+左右移動
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line
bindkey '^[[3~' delete-char

# fzf Zsh 連携（Ctrl+R 履歴検索 / Ctrl+T / Alt+C）
if command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --zsh)"
fi

# Starship プロンプト
if [[ "$TERM" != "dumb" && "$TERM" != "linux" ]] && command -v starship >/dev/null 2>&1; then
  prompt off 2>/dev/null || true
  eval "$(starship init zsh)"
fi

# direnv
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi
