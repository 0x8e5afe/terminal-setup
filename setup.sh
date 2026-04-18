#!/usr/bin/env bash
# =============================================================================
#  setup.sh — Ultimate Terminal Setup: Hyper + Oh My Zsh (macOS & Linux)
#  Author:    byreference.net
#  Tested on: macOS 13+, Ubuntu 22.04+, Debian 12+, Arch Linux
# =============================================================================

set -euo pipefail

# ─── Colors ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

# ─── Helpers ──────────────────────────────────────────────────────────────────
info()    { echo -e "${CYAN}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}[ERROR]${RESET} $*" >&2; exit 1; }
step()    { echo -e "\n${BOLD}${BLUE}══▶ $*${RESET}"; }

# ─── Detect OS ───────────────────────────────────────────────────────────────
detect_os() {
  if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
  elif [[ -f /etc/os-release ]]; then
    source /etc/os-release
    case "$ID" in
      ubuntu|debian|linuxmint|pop|kali|parrot|raspbian) OS="debian" ;;
      arch|manjaro|endeavouros)    OS="arch"   ;;
      fedora|rhel|centos)          OS="fedora" ;;
      *)                           OS="linux"  ;;
    esac
  else
    error "Unsupported OS. This script supports macOS, Debian/Ubuntu, and Arch Linux."
  fi
  info "Detected OS: ${BOLD}$OS${RESET}"
}

# ─── Detect Architecture ──────────────────────────────────────────────────────
detect_arch() {
  ARCH_RAW="$(uname -m)"
  case "$ARCH_RAW" in
    x86_64)          ARCH="amd64"; ARCH_ALT="x86_64";  ARCH_RPM="x86_64"  ;;
    aarch64|arm64)   ARCH="arm64"; ARCH_ALT="aarch64"; ARCH_RPM="aarch64" ;;
    armv7l)          ARCH="armhf"; ARCH_ALT="armv7";   ARCH_RPM="armhfp"  ;;
    *)               ARCH="amd64"; ARCH_ALT="x86_64";  ARCH_RPM="x86_64"
                     warn "Unknown architecture $ARCH_RAW — defaulting to amd64" ;;
  esac
  info "Detected architecture: ${BOLD}${ARCH_RAW} → ${ARCH}${RESET}"
}

# ─── Package Manager Wrappers ─────────────────────────────────────────────────
pkg_install() {
  case "$OS" in
    macos)  brew install "$@" 2>/dev/null || brew upgrade "$@" 2>/dev/null || true ;;
    debian) sudo apt-get install -y "$@" ;;
    arch)   sudo pacman -S --noconfirm --needed "$@" ;;
    fedora) sudo dnf install -y "$@" ;;
  esac
}

cask_install() {
  [[ "$OS" == "macos" ]] && (brew install --cask "$@" 2>/dev/null || true)
}

# ─── Command Existence Check ──────────────────────────────────────────────────
has() { command -v "$1" &>/dev/null; }

# =============================================================================
#  STEP 0 — Sudo & Prerequisites
# =============================================================================
detect_os
detect_arch

step "Checking prerequisites"

if [[ "$OS" != "macos" ]]; then
  sudo -v || error "This script requires sudo privileges."
  # Keep sudo alive
  while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &
fi

# =============================================================================
#  STEP 1 — Package Manager
# =============================================================================
step "Installing package manager"

if [[ "$OS" == "macos" ]]; then
  if ! has brew; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to PATH for Apple Silicon
    if [[ -f /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    fi
    success "Homebrew installed"
  else
    info "Homebrew already installed — updating..."
    brew update --quiet
  fi
elif [[ "$OS" == "debian" ]]; then
  sudo apt-get update -qq
  pkg_install curl git wget unzip fontconfig build-essential
elif [[ "$OS" == "arch" ]]; then
  sudo pacman -Syu --noconfirm
  pkg_install curl git wget unzip fontconfig base-devel
elif [[ "$OS" == "fedora" ]]; then
  sudo dnf update -y -q
  pkg_install curl git wget unzip fontconfig gcc make
fi

# =============================================================================
#  STEP 2 — Zsh
# =============================================================================
step "Installing Zsh"

if ! has zsh; then
  case "$OS" in
    macos)  pkg_install zsh ;;
    debian) pkg_install zsh ;;
    arch)   pkg_install zsh ;;
    fedora) pkg_install zsh ;;
  esac
  success "Zsh installed"
else
  success "Zsh already installed: $(zsh --version)"
fi

# Set Zsh as default shell
if [[ "$SHELL" != "$(which zsh)" ]]; then
  info "Setting Zsh as default shell..."
  ZSH_PATH=$(which zsh)
  # Add to /etc/shells if not already there
  grep -qxF "$ZSH_PATH" /etc/shells || echo "$ZSH_PATH" | sudo tee -a /etc/shells
  chsh -s "$ZSH_PATH"
  success "Default shell set to Zsh (effective on next login)"
else
  success "Zsh is already the default shell"
fi

# =============================================================================
#  STEP 3 — Oh My Zsh
# =============================================================================
step "Installing Oh My Zsh"

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  success "Oh My Zsh installed"
else
  success "Oh My Zsh already installed"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# =============================================================================
#  STEP 4 — Powerlevel10k
# =============================================================================
step "Installing Powerlevel10k theme"

P10K_DIR="$ZSH_CUSTOM/themes/powerlevel10k"
if [[ ! -d "$P10K_DIR" ]]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
  success "Powerlevel10k installed"
else
  git -C "$P10K_DIR" pull --quiet
  success "Powerlevel10k updated"
fi

# =============================================================================
#  STEP 5 — Zsh Plugins
# =============================================================================
step "Installing Zsh plugins"

install_omz_plugin() {
  local name="$1" repo="$2"
  local target="$ZSH_CUSTOM/plugins/$name"
  if [[ ! -d "$target" ]]; then
    git clone --depth=1 "$repo" "$target"
    success "Plugin installed: $name"
  else
    git -C "$target" pull --quiet
    success "Plugin updated: $name"
  fi
}

install_omz_plugin "zsh-autosuggestions"    "https://github.com/zsh-users/zsh-autosuggestions"
install_omz_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting"
install_omz_plugin "zsh-completions"         "https://github.com/zsh-users/zsh-completions"

# =============================================================================
#  STEP 6 — Modern CLI Tools
# =============================================================================
step "Installing modern CLI tools"

install_modern_tools() {
  case "$OS" in
    macos)
      pkg_install bat eza fzf fd ripgrep zoxide delta lazygit
      ;;
    debian)
      pkg_install bat fzf ripgrep fd-find

      # eza — use official apt repo (arch-aware, works on x86_64 + aarch64 + armhf)
      if ! has eza; then
        EZA_INSTALLED=false
        info "Installing eza via official apt repo..."
        if sudo apt-get install -y gpg 2>/dev/null \
          && sudo mkdir -p /etc/apt/keyrings \
          && wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc \
               | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg \
          && echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" \
               | sudo tee /etc/apt/sources.list.d/gierens.list > /dev/null \
          && sudo apt-get update -qq \
          && sudo apt-get install -y eza; then
          EZA_INSTALLED=true
        fi

        # Fallback: cargo (universal, compiles from source)
        if ! $EZA_INSTALLED; then
          warn "apt repo failed — falling back to cargo..."
          if ! has cargo; then
            pkg_install cargo
          fi
          cargo install eza && EZA_INSTALLED=true \
            && echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> "$HOME/.zshrc"
        fi

        $EZA_INSTALLED && success "eza installed" \
          || warn "eza could not be installed — skipping (aliases won't work until you install it manually)"
      else
        success "eza already installed"
      fi

      # zoxide (install script is arch-aware)
      if ! has zoxide; then
        curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
        success "zoxide installed"
      fi

      # delta (git-delta)
      if ! has delta; then
        DELTA_TAG=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
        DELTA_URL="https://github.com/dandavison/delta/releases/download/${DELTA_TAG}/git-delta_${DELTA_TAG}_${ARCH}.deb"
        curl -fsSLo /tmp/delta.deb "$DELTA_URL" \
          || { warn "delta .deb not found for ${ARCH}, skipping"; rm -f /tmp/delta.deb; }
        if [[ -f /tmp/delta.deb ]]; then
          sudo dpkg -i /tmp/delta.deb
          rm -f /tmp/delta.deb
          success "delta installed"
        fi
      fi

      # lazygit
      if ! has lazygit; then
        LG_TAG=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
        LG_ARCH="${ARCH}"
        LG_URL="https://github.com/jesseduffield/lazygit/releases/download/${LG_TAG}/lazygit_${LG_TAG#v}_Linux_${LG_ARCH}.tar.gz"
        if curl -fsSLo /tmp/lazygit.tar.gz "$LG_URL" 2>/dev/null; then
          mkdir -p /tmp/lg_extract
          tar -xzf /tmp/lazygit.tar.gz -C /tmp/lg_extract
          LG_BIN=$(find /tmp/lg_extract -type f -name "lazygit" | head -1)
          if [[ -n "$LG_BIN" ]]; then
            sudo install -m 755 "$LG_BIN" /usr/local/bin/lazygit
            success "lazygit installed"
          else
            warn "lazygit binary not found in archive, skipping"
          fi
          rm -rf /tmp/lazygit.tar.gz /tmp/lg_extract
        else
          warn "lazygit not available for ${LG_ARCH}, skipping"
        fi
      fi

      # bat symlink (Debian installs it as 'batcat')
      if has batcat && ! has bat; then
        sudo ln -sf "$(which batcat)" /usr/local/bin/bat
        success "bat symlink created"
      fi

      # fd symlink (Debian installs it as 'fdfind')
      if has fdfind && ! has fd; then
        sudo ln -sf "$(which fdfind)" /usr/local/bin/fd
        success "fd symlink created"
      fi
      ;;
    arch)
      pkg_install bat eza fzf fd ripgrep zoxide git-delta lazygit
      ;;
    fedora)
      pkg_install bat eza fzf fd-find ripgrep zoxide
      if ! has delta; then
        DELTA_TAG=$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
        DELTA_URL="https://github.com/dandavison/delta/releases/download/${DELTA_TAG}/git-delta-${DELTA_TAG}-${ARCH_ALT}-unknown-linux-gnu.tar.gz"
        curl -fsSLo /tmp/delta.tar.gz "$DELTA_URL"
        sudo tar -xzf /tmp/delta.tar.gz -C /usr/local/bin delta
        rm -f /tmp/delta.tar.gz
      fi
      ;;
  esac
}

install_modern_tools

# =============================================================================
#  STEP 7 — Nerd Font (JetBrains Mono NF)
# =============================================================================
step "Installing JetBrains Mono Nerd Font"

FONTS_DIR="$HOME/.local/share/fonts"
[[ "$OS" == "macos" ]] && FONTS_DIR="$HOME/Library/Fonts"

mkdir -p "$FONTS_DIR"

if ! ls "$FONTS_DIR"/JetBrainsMono* &>/dev/null 2>&1; then
  info "Fetching latest Nerd Fonts release tag..."
  NF_TAG=$(curl -fsSL https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest \
    | grep '"tag_name"' | head -1 | cut -d'"' -f4)
  NF_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${NF_TAG}/JetBrainsMono.tar.xz"

  info "Downloading JetBrains Mono Nerd Font ${NF_TAG}..."
  curl -fsSL "$NF_URL" -o /tmp/JetBrainsMono.tar.xz
  tar -xJf /tmp/JetBrainsMono.tar.xz -C "$FONTS_DIR" '*.ttf' 2>/dev/null || \
    tar -xJf /tmp/JetBrainsMono.tar.xz -C "$FONTS_DIR"
  rm -f /tmp/JetBrainsMono.tar.xz

  if [[ "$OS" != "macos" ]]; then
    fc-cache -fv "$FONTS_DIR" &>/dev/null
  fi
  success "JetBrains Mono Nerd Font installed"
else
  success "JetBrains Mono Nerd Font already present"
fi

# =============================================================================
#  STEP 8 — Write ~/.zshrc
# =============================================================================
step "Writing ~/.zshrc"

# Backup existing .zshrc
if [[ -f "$HOME/.zshrc" ]]; then
  cp "$HOME/.zshrc" "$HOME/.zshrc.bak.$(date +%Y%m%d_%H%M%S)"
  info "Backed up existing .zshrc"
fi

cat > "$HOME/.zshrc" << 'ZSHRC_EOF'
# =============================================================================
#  ~/.zshrc — Ultimate Terminal Setup
#  Generated by setup.sh — 0x8e5afe
# =============================================================================

# ── Powerlevel10k Instant Prompt (must be first) ──────────────────────────────
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ── Oh My Zsh ─────────────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-completions
  fzf
  docker
  docker-compose
  z
  extract
  copypath
  copyfile
  history
  colored-man-pages
  command-not-found
)

source $ZSH/oh-my-zsh.sh

# ── Zoxide (smart cd) ─────────────────────────────────────────────────────────
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
fi

# ── Modern CLI Aliases ────────────────────────────────────────────────────────
command -v bat     &>/dev/null && alias cat='bat --paging=never'
command -v eza     &>/dev/null && alias ls='eza --icons'
command -v eza     &>/dev/null && alias ll='eza -lah --icons --git'
command -v eza     &>/dev/null && alias lt='eza --tree --icons --level=2'
command -v fd      &>/dev/null && alias find='fd'
command -v rg      &>/dev/null && alias grep='rg'
command -v lazygit &>/dev/null && alias lg='lazygit'
command -v nvim    &>/dev/null && alias vim='nvim' && alias vi='nvim'

# ── Navigation Aliases ────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# ── Git Shortcuts ─────────────────────────────────────────────────────────────
alias gs='git status'
alias ga='git add .'
alias gc='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gco='git checkout'
alias gb='git branch'
alias gl='git log --oneline --graph --decorate --all'
alias gd='git diff'
alias gds='git diff --staged'

# ── Safety Nets ───────────────────────────────────────────────────────────────
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# ── Utility Aliases ───────────────────────────────────────────────────────────
alias reload='source ~/.zshrc && echo "Reloaded!"'
alias path='echo $PATH | tr ":" "\n"'
alias myip='curl -s ifconfig.me && echo'
alias ports='ss -tulanp 2>/dev/null || netstat -tulanp 2>/dev/null'
alias dush='du -sh * | sort -rh | head -20'
alias timestamp='date +%Y%m%d_%H%M%S'

# Clipboard-aware pubkey copy
pubkey() {
  local key="${1:-$HOME/.ssh/id_ed25519.pub}"
  if [[ ! -f "$key" ]]; then key="$HOME/.ssh/id_rsa.pub"; fi
  if [[ "$OSTYPE" == "darwin"* ]]; then
    cat "$key" | pbcopy && echo "Public key copied to clipboard"
  else
    cat "$key" | xclip -sel clip 2>/dev/null || cat "$key" | xsel --clipboard 2>/dev/null || cat "$key"
  fi
}

# Create and enter directory
mkcd() { mkdir -p "$1" && cd "$1"; }

# Extract any archive
extract() {
  case "$1" in
    *.tar.bz2)  tar -xjf "$1"  ;;
    *.tar.gz)   tar -xzf "$1"  ;;
    *.tar.xz)   tar -xJf "$1"  ;;
    *.bz2)      bunzip2 "$1"   ;;
    *.rar)      unrar x "$1"   ;;
    *.gz)       gunzip "$1"    ;;
    *.tar)      tar -xf "$1"   ;;
    *.tbz2)     tar -xjf "$1"  ;;
    *.tgz)      tar -xzf "$1"  ;;
    *.zip)      unzip "$1"     ;;
    *.Z)        uncompress "$1";;
    *.7z)       7z x "$1"      ;;
    *)          echo "'$1' cannot be extracted via extract()" ;;
  esac
}

# ── FZF Configuration ─────────────────────────────────────────────────────────
if command -v fzf &>/dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_DEFAULT_OPTS='
    --height 40%
    --layout=reverse
    --border rounded
    --info=inline
    --color=bg+:#1e2030,bg:#0d1117,spinner:#89ddff,hl:#ff79c6
    --color=fg:#c9d1d9,header:#6e7681,info:#89ddff,pointer:#ff79c6
    --color=marker:#ff79c6,fg+:#f8f8f2,prompt:#89ddff,hl+:#ff79c6
  '
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'

  # Preview with bat if available
  if command -v bat &>/dev/null; then
    export FZF_CTRL_T_OPTS='--preview "bat --color=always --style=numbers {}"'
    alias fzfp='fzf --preview "bat --color=always --style=numbers {}"'
  fi

  # Source fzf keybindings
  [[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh
  [[ -f /usr/share/doc/fzf/examples/key-bindings.zsh ]] && \
    source /usr/share/doc/fzf/examples/key-bindings.zsh
  [[ -f /usr/share/doc/fzf/examples/completion.zsh ]] && \
    source /usr/share/doc/fzf/examples/completion.zsh
fi

# ── Autosuggestions ───────────────────────────────────────────────────────────
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=50
bindkey '^ ' autosuggest-accept  # Ctrl+Space to accept suggestion

# ── History ───────────────────────────────────────────────────────────────────
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY

# ── Completion ────────────────────────────────────────────────────────────────
autoload -U compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# ── Environment ───────────────────────────────────────────────────────────────
export EDITOR='nvim'
export VISUAL='nvim'
export LANG=en_US.UTF-8
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"  # bat-powered man pages

# ── Powerlevel10k ─────────────────────────────────────────────────────────────
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh
ZSHRC_EOF

success ".zshrc written"

# =============================================================================
#  STEP 9 — Git delta configuration
# =============================================================================
step "Configuring git delta"

if has delta; then
  git config --global core.pager delta
  git config --global interactive.diffFilter "delta --color-only"
  git config --global delta.navigate true
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
  git config --global delta.syntax-theme "GitHub"
  git config --global merge.conflictstyle diff3
  git config --global diff.colorMoved default
  success "git delta configured"
fi

# =============================================================================
#  STEP 10 — Hyper Config (macOS only)
# =============================================================================
if [[ "$OS" == "macos" ]]; then
step "Writing Hyper configuration"

HYPER_CONFIG="$HOME/.hyper.js"

cat > "$HYPER_CONFIG" << 'HYPER_EOF'
// ~/.hyper.js — minimal setup (0x8e5afe)
module.exports = {
  config: {
    updateChannel: 'stable',

    // ── Typography ──────────────────────────────────────────────────────────
    fontSize: 13,
    fontFamily: '"JetBrainsMono Nerd Font", "JetBrains Mono", monospace',
    fontWeight: 'normal',
    fontWeightBold: 'bold',
    lineHeight: 1.35,
    letterSpacing: 0,

    // ── Cursor ──────────────────────────────────────────────────────────────
    cursorShape: 'BEAM',
    cursorBlink: true,
    cursorColor: '#58a6ff',
    cursorAccentColor: '#090c10',

    // ── Colors ──────────────────────────────────────────────────────────────
    backgroundColor: '#090c10',   // near-black, not pure #000
    foregroundColor: '#adbac7',
    selectionColor:  'rgba(88,166,255,0.15)',
    borderColor:     '#090c10',   // invisible border = frameless feel

    // Minimal ANSI palette (muted, low saturation)
    colors: {
      black:        '#1c2128',
      red:          '#e06c75',
      green:        '#5dbe8a',
      yellow:       '#c9a84c',
      blue:         '#4d9de0',
      magenta:      '#9d7cd8',
      cyan:         '#4dbdcb',
      white:        '#adbac7',
      lightBlack:   '#444c56',
      lightRed:     '#f47067',
      lightGreen:   '#6bc46d',
      lightYellow:  '#daaa3f',
      lightBlue:    '#6cb6ff',
      lightMagenta: '#b083f0',
      lightCyan:    '#56d4dd',
      lightWhite:   '#cdd9e5',
    },

    // ── Behaviour ───────────────────────────────────────────────────────────
    shell: '/bin/zsh',
    shellArgs: ['--login'],
    env: {},
    bell: false,
    copyOnSelect: true,
    scrollback: 10000,
    macOptionSelectionMode: 'vertical',

    // ── Minimal Chrome ──────────────────────────────────────────────────────
    css: `
      /* Hide the header bar shadow for a flat look */
      .header_header { box-shadow: none !important; }
      /* Subtle tab underline instead of background fill */
      .tabs_tab.tab_active { border-bottom: 2px solid #4d9de0 !important; }
    `,
    termCSS: '',
  },

  // ── Plugins (essentials only) ─────────────────────────────────────────────
  plugins: [
    'hypercwd',       // new tab inherits current directory
    'hyper-search',   // Ctrl+F search
    'hyper-pane',     // split panes
  ],

  localPlugins: [],
  keymaps: {},
};
HYPER_EOF

success "Hyper config written to ~/.hyper.js"

# =============================================================================
#  STEP 11 — Install Hyper (macOS only via Homebrew Cask)
# =============================================================================
step "Installing Hyper terminal"

if ! has hyper; then
  cask_install hyper && success "Hyper installed"
else
  success "Hyper already installed"
fi

# =============================================================================
#  STEP 12 — Install Hyper plugins
# =============================================================================
step "Installing Hyper plugins"

if has hyper; then
  for plugin in \
    hypercwd \
    hyper-search \
    hyper-pane
  do
    hyper install "$plugin" 2>/dev/null \
      && success "Hyper plugin: $plugin" \
      || warn "Could not install $plugin (run manually: hyper install $plugin)"
  done
else
  warn "Hyper binary not found after install — run plugins manually once Hyper is open."
fi

else
  # Linux: skip Hyper entirely
  step "Skipping Hyper (Linux — install manually from https://hyper.is if needed)"
  info "On Linux, Hyper is not installed by this script."
  info "To install manually:"
  info "  Debian/Ubuntu → download .deb from https://hyper.is and run: sudo dpkg -i hyper_*.deb"
  info "  Arch          → yay -S hyper"
  info "  Fedora        → download .rpm from https://hyper.is"
fi  # end macOS-only block

# =============================================================================
#  DONE
# =============================================================================
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════════════════════╗${RESET}"
echo -e "${GREEN}${BOLD}║   Setup complete! Your terminal is now legendary.    ║${RESET}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  ${CYAN}Next steps:${RESET}"
echo -e "  1. ${BOLD}Restart your terminal${RESET} (or run: ${YELLOW}exec zsh${RESET})"
if [[ "$OS" == "macos" ]]; then
echo -e "  2. Set font in Hyper to ${BOLD}JetBrainsMono Nerd Font${RESET}"
else
echo -e "  2. ${BOLD}Set your terminal font to 'JetBrainsMono Nerd Font'${RESET}"
echo -e "     GNOME Terminal → Preferences → Profile → Text → Custom font"
echo -e "     Konsole        → Settings → Edit Profile → Appearance → Font"
echo -e "     Tilix          → Preferences → Profile → Appearance → Font"
echo -e "     VS Code        → settings.json → ${YELLOW}\"terminal.integrated.fontFamily\": \"JetBrainsMono Nerd Font\"${RESET}"
fi
echo -e "  3. Run ${YELLOW}p10k configure${RESET} to customize your prompt"
echo -e "  4. Enjoy your setup! 🚀"
echo ""
echo -e "  Blog post: ${BLUE}https://byreference.net/hyper-zsh-powerlevel10k-my-2026-terminal-stack${RESET}"
echo ""