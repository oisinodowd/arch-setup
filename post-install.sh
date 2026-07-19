#!/usr/bin/env bash
# =============================================================================
# 🏔️ Arch Linux Post-Install Setup Script
# =============================================================================
# Run this after a fresh Arch install with:
#   curl -fsSL https://your-url/post-install.sh | bash
# OR (from USB):
#   sudo mount /dev/sdb1 /mnt/usb  &&  cp /mnt/usb/post-install.sh ~/ && bash ~/post-install.sh
# =============================================================================
set -euo pipefail

# ─── Colors ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

log()   { echo -e "${GREEN}[✓]${NC} $1"; }
info()  { echo -e "${BLUE}[ℹ]${NC} $1"; }
warn()  { echo -e "${YELLOW}[⚠]${NC} $1"; }
err()   { echo -e "${RED}[✗]${NC} $1"; }
header(){ echo -e "\n${MAGENTA}═══════════════════════════════════════════════${NC}"; echo -e "${CYAN}  $1${NC}"; echo -e "${MAGENTA}═══════════════════════════════════════════════${NC}\n"; }

# ─── Pre-flight check ────────────────────────────────────────────────────────
header "Pre-Flight Check"

if [[ $EUID -eq 0 ]]; then
    err "This script should NOT be run as root. Run as your normal user."
    exit 1
fi

info "Checking internet connection..."
if ! ping -c 1 archlinux.org &>/dev/null; then
    err "No internet connection. Please connect and try again."
    exit 1
fi
log "Internet connected"

# ─── System Update ────────────────────────────────────────────────────────────
header "System Update"

info "Updating system packages..."
sudo pacman -Syu --noconfirm
log "System updated"

# ─── Install Paru (AUR Helper) ───────────────────────────────────────────────
header "Installing Paru (AUR Helper)"

if command -v paru &>/dev/null; then
    log "Paru already installed"
else
    info "Cloning paru-bin..."
    git clone https://aur.archlinux.org/paru-bin.git /tmp/paru-bin
    cd /tmp/paru-bin
    makepkg -si --noconfirm
    cd ~
    rm -rf /tmp/paru-bin
    log "Paru installed"
fi

# ─── Desktop Environment ─────────────────────────────────────────────────────
header "Installing Hyprland Ecosystem"

info "Installing Hyprland and core utilities..."
sudo pacman -S --noconfirm --needed \
    hyprland hyprpaper hyprlock hypridle \
    waybar rofi-wayland swaync \
    kitty mako dunst \
    qt5-wayland qt6-wayland \
    xdg-desktop-portal-hyprland \
    polkit-gnome \
    brightnessctl playerctl grimblast \
    wl-clipboard

info "Installing NVIDIA support packages..."
sudo pacman -S --noconfirm --needed \
    nvidia-dkms nvidia-utils nvidia-settings

info "Installing NVIDIA VA-API (AUR)..."
paru -S --noconfirm --needed \
    libva-nvidia-driver-git

log "Desktop environment installed"

# ─── Development Tools ───────────────────────────────────────────────────────
header "Installing Development Tools"

info "Installing languages and runtimes..."
sudo pacman -S --noconfirm --needed \
    neovim nodejs npm yarn python python-pip \
    go rust golang-tools \
    base-devel cmake \
    lazygit lazydocker \
    docker docker-compose \
    postgresql redis \
    sqlite

info "Installing CLI productivity tools..."
sudo pacman -S --noconfirm --needed \
    git curl wget \
    bat eza ripgrep fd procs btm \
    fzf zoxide yazi \
    stow jq unzip zip \
    tree-sitter neofetch fastfetch \
    htop btop ncdu duf dua-cli \
    sd tealdeer \
    unrar p7zip

info "Installing version managers..."
paru -S --noconfirm --needed \
    fnm-bin nvm

info "Installing GitHub CLI..."
sudo pacman -S --noconfirm --needed github-cli

log "Development tools installed"

# ─── Fonts & Icons ───────────────────────────────────────────────────────────
header "Installing Fonts & Theming"

info "Installing Nerd Fonts..."
sudo pacman -S --noconfirm --needed \
    ttf-jetbrains-mono-nerd ttf-firacode-nerd \
    ttf-nerd-fonts-symbols ttf-nerd-fonts-symbols-mono \
    noto-fonts noto-fonts-emoji noto-fonts-cjk \
    ttf-font-awesome

info "Installing icon themes..."
sudo pacman -S --noconfirm --needed \
    papirus-icon-theme papirus-folders-catppuccin-git

info "Installing Catppuccin GTK theme..."
paru -S --noconfirm --needed \
    catppuccin-gtk-theme-macchiato \
    catppuccin-cursors-mocha

info "Installing cursor theme..."
sudo pacman -S --noconfirm --needed \
    bibata-cursor-theme

log "Fonts and theming installed"

# ─── Shell & Terminal ────────────────────────────────────────────────────────
header "Setting Up Shell"

info "Installing Zsh enhancements..."
sudo pacman -S --noconfirm --needed \
    zsh zsh-completions zsh-autosuggestions zsh-syntax-highlighting

info "Installing Starship prompt..."
paru -S --noconfirm --needed starship

info "Setting Zsh as default shell..."
if [[ $SHELL != "/usr/bin/zsh" ]]; then
    chsh -s /usr/bin/zsh
    log "Default shell set to Zsh (log out and back in to take effect)"
else
    log "Zsh is already the default shell"
fi

log "Shell configured"

# ─── Applications ────────────────────────────────────────────────────────────
header "Installing Daily Applications"

info "Installing browsers..."
sudo pacman -S --noconfirm --needed firefox chromium
paru -S --noconfirm --needed brave-bin

info "Installing communication tools..."
sudo pacman -S --noconfirm --needed discord
paru -S --noconfirm --needed slack-desktop

info "Installing media & utilities..."
sudo pacman -S --noconfirm --needed \
    thunar file-roller \
    mpv vlc \
    obsidian \
    bitwarden bitwarden-cli \
    flameshot \
    pavucontrol pulsemixer \
    easyeffects \
    blueman

info "Installing network tools..."
sudo pacman -S --noconfirm --needed \
    nm-connection-editor network-manager-applet \
    openssh openvpn wireguard-tools

info "Installing Mullvad VPN (AUR)..."
paru -S --noconfirm --needed \
    mullvad-vpn-bin

log "Applications installed"

# ─── Docker Setup ────────────────────────────────────────────────────────────
header "Setting Up Docker"

info "Enabling Docker..."
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
log "Docker enabled (group changes take effect after logout)"

# ─── System Services ─────────────────────────────────────────────────────────
header "Enabling System Services"

info "Enabling services..."
sudo systemctl enable --now bluetooth
sudo systemctl enable --now fstrim.timer
sudo systemctl enable --now systemd-resolved
sudo systemctl enable --now pkgfile-update.timer

log "System services enabled"

# ─── Create Directories ──────────────────────────────────────────────────────
header "Creating Project Directories"

mkdir -p ~/{dev,workspace,projects,Pictures/Screenshots,Pictures/Wallpapers,playground}
log "Project directories created"

# ─── Download a Default Wallpaper ────────────────────────────────────────────
header "Downloading Wallpaper"

if [[ ! -f ~/Pictures/Wallpapers/default.jpg ]]; then
    info "Downloading a Catppuccin wallpaper..."
    curl -fsSL -o ~/Pictures/Wallpapers/default.jpg \
        "https://raw.githubusercontent.com/catppuccin/wallpapers/main/landscapes/forest_autumn.jpg" || \
    warn "Could not download wallpaper - add your own to ~/Pictures/Wallpapers/"
fi
log "Wallpaper ready"

# ─── Apply Dotfiles ──────────────────────────────────────────────────────────
header "Setting Up Dotfiles"

if [[ -d ~/dotfiles ]]; then
    info "Dotfiles directory already exists. Linking configs..."
    # If using stow
    cd ~/dotfiles
    stow -t ~ config 2>/dev/null || {
    # Manual copy (stow needs a different structure - keeping it simple)
    info "Copying configs..."
    mkdir -p ~/.config
    for dir in hypr waybar kitty rofi swaync nvim wlogout; do
        if [[ -d "config/$dir" ]]; then
            cp -rn "config/$dir" ~/.config/ 2>/dev/null || true
        fi
    done
    # Make wallpaper script executable
    chmod +x ~/.config/hypr/scripts/random-wallpaper.sh 2>/dev/null || true
    [[ -f .zshrc ]] && cp -n .zshrc ~/.zshrc
    [[ -f config/starship.toml ]] && mkdir -p ~/.config && cp -n config/starship.toml ~/.config/starship.toml
    }
    log "Dotfiles applied"
else
    info "No dotfiles directory found. You'll need to clone or copy your dotfiles later."
    info "mkdir -p ~/dotfiles && cd ~/dotfiles && git init"
fi

# ─── NVIDIA Post-Install Checks ──────────────────────────────────────────────
header "NVIDIA Configuration Check"

if lspci | grep -i nvidia &>/dev/null; then
    info "NVIDIA GPU detected. Verifying configuration..."

    # Check if nvidia modules are in mkinitcpio
    if grep -q "nvidia" /etc/mkinitcpio.conf 2>/dev/null; then
        log "NVIDIA modules found in mkinitcpio.conf"
    else
        warn "NVIDIA modules NOT in mkinitcpio.conf."
        info "Add 'nvidia nvidia_modeset nvidia_uvm nvidia_drm' to MODULES=()"
        info "Then run: sudo mkinitcpio -P"
    fi

    # Check kernel parameters
    if [[ -f /boot/loader/entries/arch.conf ]]; then
        if grep -q "nvidia_drm.modeset=1" /boot/loader/entries/arch.conf; then
            log "NVIDIA kernel parameters set ✓"
        else
            warn "Add 'nvidia_drm.modeset=1 nvidia_drm.fbdev=1' to your kernel params"
        fi
    fi
else
    info "No NVIDIA GPU detected - skipping NVIDIA checks"
fi

# ─── Git Configuration ──────────────────────────────────────────────────────
header "Git Setup"

if ! git config --global user.name &>/dev/null; then
    warn "Git user not configured. Please set:"
    info "  git config --global user.name 'Your Name'"
    info "  git config --global user.email 'your@email.com'"
fi

info "Setting sensible Git defaults..."
git config --global init.defaultBranch main 2>/dev/null || true
git config --global pull.rebase true 2>/dev/null || true
git config --global fetch.prune true 2>/dev/null || true
log "Git defaults configured"

# ─── Install Neovim Plugins ────────────────────────────────────────────────
header "Setting Up Neovim"

if command -v nvim &>/dev/null; then
    info "Installing Neovim plugins (headless)..."
    nvim --headless "+Lazy! sync" +qa 2>/dev/null || \
        warn "Neovim plugin install failed - run :Lazy sync inside nvim"
    log "Neovim configured"
fi

# ─── Summary ─────────────────────────────────────────────────────────────────
header "🎉 Installation Complete!"

echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Your Arch Linux system is ready!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}  Next steps:${NC}"
echo ""
echo -e "  ${GREEN}1.${NC} Log out and back in (or reboot) to apply:"
echo -e "     • Shell change (zsh)"
echo -e "     • Docker group"
echo ""

echo -e "  ${GREEN}2.${NC} Start Hyprland:"
echo -e "     ${MAGENTA}Hyprland${NC}"
echo ""

echo -e "  ${GREEN}3.${NC} Set up Git:"
echo -e "     ${MAGENTA}git config --global user.name 'Your Name'${NC}"
echo -e "     ${MAGENTA}git config --global user.email 'your@email.com'${NC}"
echo ""

echo -e "  ${GREEN}4.${NC} Configure dotfiles if not done:"
echo -e "     ${MAGENTA}cp -r ~/dotfiles/config/* ~/.config/${NC}"
echo ""

echo -e "  ${GREEN}5.${NC} Start Docker databases (optional):"
echo -e "     ${MAGENTA}docker run -d --name postgres -e POSTGRES_PASSWORD=dev -p 5432:5432 postgres:16${NC}"
echo -e "     ${MAGENTA}docker run -d --name redis -p 6379:6379 redis:7${NC}"
echo ""

echo -e "  ${GREEN}6.${NC} Authenticate with services:"
echo -e "     ${MAGENTA}gh auth login${NC}"
echo ""

echo -e "${YELLOW}  Quick reference:${NC}"
echo -e "     ${MAGENTA}SUPER+Return${NC} = Terminal"
echo -e "     ${MAGENTA}SUPER+D${NC}      = App launcher"
echo -e "     ${MAGENTA}SUPER+Q${NC}      = Close window"
echo -e "     ${MAGENTA}SUPER+1-9${NC}    = Switch workspace"
echo -e "     ${MAGENTA}SUPER+L${NC}      = Lock screen"
echo ""

log "Enjoy your Arch + Hyprland setup! 🏔️✨"
