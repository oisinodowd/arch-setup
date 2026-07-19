# =============================================================================
# .zshrc — Z Shell Configuration 🏔️ Arch + Hyprland
# =============================================================================

# ─── Prompt Setup (Pure Power) ──────────────────────────────────────────────
# We use starship — install with: paru -S starship
eval "$(starship init zsh)"

# ─── Plugins (via zinit or manual) ──────────────────────────────────────────
# Using zinit for lightweight plugin management
# Install: bash -c "$(curl --fail --show-error --silent --location https://raw.githubusercontent.com/zdharma-continuum/zinit/HEAD/scripts/install.sh)"
typeset -A ZINIT
ZINIT[BIN_DIR]="$HOME/.local/share/zinit/bin"
ZINIT[HOME_DIR]="$HOME/.local/share/zinit"

# Auto-load zinit if installed
if [[ -f "${ZINIT[BIN_DIR]}/zinit.zsh" ]]; then
    source "${ZINIT[BIN_DIR]}/zinit.zsh"

    # Syntax highlighting (must be last plugin sourced)
    zinit ice wait lucid atinit"ZINIT[COMPINIT_OPTS]=-C; zicompinit; zicdreplay"
    zinit light zsh-users/zsh-syntax-highlighting

    # Autosuggestions
    zinit ice wait lucid atload"_zsh_autosuggest_start"
    zinit light zsh-users/zsh-autosuggestions

    # Completions
    zinit ice wait lucid blockf
    zinit light zsh-users/zsh-completions

    # History substring search (Ctrl+R)
    zinit ice wait lucid
    zinit light zsh-users/zsh-history-substring-search

    # Fast syntax highlighting (modern replacement)
    # zinit ice wait lucid
    # zinit light zdharma-continuum/fast-syntax-highlighting

    # Ctrl+P/N for history search
    bindkey '^P' history-substring-search-up
    bindkey '^N' history-substring-search-down
fi

# ─── Homebrew (if installed) ────────────────────────────────────────────────
if type brew &>/dev/null; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# ─── History Settings ────────────────────────────────────────────────────────
HISTSIZE=100000
SAVEHIST=100000
HISTFILE="$HOME/.zsh_history"
setopt SHARE_HISTORY
setopt HIST_VERIFY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt INC_APPEND_HISTORY
setopt AUTO_CD

# ─── Completions ──────────────────────────────────────────────────────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' verbose yes
zstyle ':completion:*' group-name ''

# ─── Path ────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$HOME/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH"

# ─── Editor ──────────────────────────────────────────────────────────────────
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"

# ─── FZF (Fuzzy Finder) ──────────────────────────────────────────────────────
# Install: paru -S fzf
if type fzf &>/dev/null; then
    source /usr/share/fzf/key-bindings.zsh
    source /usr/share/fzf/completion.zsh
    export FZF_DEFAULT_OPTS="--height 60% --layout=reverse --border --preview 'bat --color=always {}'"
    export FZF_CTRL_T_OPTS="--preview 'bat --color=always {}'"
    export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:wrap"

    # FZF search through all commands
    fzf-history() {
        selected=$(fc -l 1 | fzf +s --tac +m)
        if [[ -n "$selected" ]]; then
            BUFFER="${selected#*  }"
            zle accept-line
        fi
    }
    zle -N fzf-history
    bindkey '^R' fzf-history
fi

# ─── Aliases ──────────────────────────────────────────────────────────────────
# Modern replacements (install these)
alias ls='eza -la --icons --group-directories-first'
alias ll='eza -l --icons --group-directories-first'
alias la='eza -la --icons --group-directories-first'
alias lt='eza -la --icons --tree --level=2'
alias cat='bat --paging=never'
alias grep='rg'
alias top='btm'
alias ps='procs'
alias du='dua'
alias find='fd'
alias sed='sd'
alias df='duf'

# Git
alias g='git'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gst='git status'
alias gl='git log --oneline --graph --decorate'
alias gd='git diff'
alias gr='git rebase'
alias gb='git branch'
alias lg='lazygit'

# Docker
alias d='docker'
alias dc='docker compose'
alias dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
alias dst='docker stop'
alias dl='docker logs -f'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dce='docker compose exec'

# System
alias update='paru -Syu --combinedupgrade'
alias upgrade='paru -Syu'
alias cleanup='paru -Sc && paru -cc'
alias orphans='paru -Qdt'
alias rmorphans='paru -Rns $(paru -Qtdq)'
alias disks='df -h'
alias ports='ss -tulanp'
alias myip='curl -s ifconfig.me'
alias weather='curl wttr.in'
alias systemctl='sudo systemctl'
alias journal='sudo journalctl -f'

# Neovim
alias nv='nvim'
alias nvconfig='cd ~/.config/nvim && nvim'
alias dotfiles='cd ~/dotfiles'

# Yazi (file manager)
alias y='yazi'

# ─── Development Directories ────────────────────────────────────────────────
alias dev='cd ~/dev'
alias ws='cd ~/workspace'
alias projects='cd ~/projects'

# ─── Database Aliases (Docker) ──────────────────────────────────────────────
alias db-up='docker start postgres redis 2>/dev/null || (docker run -d --name postgres -e POSTGRES_PASSWORD=dev -p 5432:5432 postgres:16 && docker run -d --name redis -p 6379:6379 redis:7)'
alias db-down='docker stop postgres redis'
alias db-psql='docker exec -it postgres psql -U postgres'

# ─── Fun / Utility ──────────────────────────────────────────────────────────
matrix() {
    echo -e '\e[32m'; while true; do echo -n "$(head -c1 /dev/urandom | xxd -p | sed 's/./& /g')"; done
}
alias hack='matrix'

# ─── Node.js Version Manager (fnm) ──────────────────────────────────────────
# Install: paru -S fnm
if type fnm &>/dev/null; then
    eval "$(fnm env --use-on-cd)"
fi

# ─── Rust ──────────────────────────────────────────────────────────────────────
if [ -f "$HOME/.cargo/env" ]; then
    source "$HOME/.cargo/env"
fi

# ─── Go ──────────────────────────────────────────────────────────────────────
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# ─── Docker (rootless mode) ──────────────────────────────────────────────────
# Only needed if running Docker rootless
# export DOCKER_HOST=unix:///run/user/1000/docker.sock

# ─── Flutter ─────────────────────────────────────────────────────────────────
export CHROME_EXECUTABLE=/usr/bin/chromium

# ─── SSH Agent ──────────────────────────────────────────────────────────────
if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" &>/dev/null
fi
ssh-add --apple-load-keychain 2>/dev/null || true

# ─── Zoxide (smarter cd) ────────────────────────────────────────────────────
# Install: paru -S zoxide
if type zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
    alias cd='z'
fi

# ─── Thefuck (correct previous command) ─────────────────────────────────────
# Install: paru -S thefuck
if type thefuck &>/dev/null; then
    eval "$(thefuck --alias)"
fi

# ─── Bat theme ──────────────────────────────────────────────────────────────
export BAT_THEME="Catppuccin-mocha"

# ─── Micromamba (Python/Conda alternative) ──────────────────────────────────
# if type micromamba &>/dev/null; then
#     micromamba shell init -s zsh
# fi

# ─── Keybindings ────────────────────────────────────────────────────────────
bindkey -e
bindkey '^[[3~' delete-char     # Delete key
bindkey '^[[5~' beginning-of-line  # Page Up → Home
bindkey '^[[6~' end-of-line        # Page Down → End

# ─── Terminal Title ─────────────────────────────────────────────────────────
precmd() {
    print -Pn "\e]0;%~\a"
}
preexec() {
    echo -n "\e]0;${1%% *}\a"
}

# ─── Welcome Message ────────────────────────────────────────────────────────
if command -v fastfetch &>/dev/null; then
    fastfetch --logo
elif command -v neofetch &>/dev/null; then
    neofetch
fi
