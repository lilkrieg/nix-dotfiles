# ── PATH ─────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/.spicetify:$HOME/go/bin:$PATH"

# ── Oh My Zsh ────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
plugins=(
  git
  zsh-autosuggestions
  fast-syntax-highlighting
)

# Completions de paquetes instalados en el perfil de usuario (NixOS).
if [[ -d "$HOME/.nix-profile/share/zsh/site-functions" ]]; then
  fpath+=("$HOME/.nix-profile/share/zsh/site-functions")
fi

if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# ── Prompt / navegación ──────────────────────────────────────────────
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# ── Aliases ──────────────────────────────────────────────────────────
alias ls="eza --icons=auto --group-directories-first"
alias ll="eza -lah --icons=auto --group-directories-first"
alias la="eza -a --icons=auto --group-directories-first"
alias tree="eza --tree --icons=auto"
alias cat="bat"
alias clr="clear"
alias ffst="fastfetch"
alias gs="git status"
alias ga="git add"
alias gc="git commit"
alias gp="git push"
alias gl="git log --oneline --graph --decorate"
alias edt="nvim"

# ── Historial ────────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# ── Entorno ──────────────────────────────────────────────────────────
export BAT_THEME="ansi"
export EDITOR=nvim
export VISUAL=nvim
export SUDO_EDITOR=nvim
