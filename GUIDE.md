# 🏔️ Arch Linux + Hyprland: The Definitive Developer Setup (2026)

> **Target:** Dual boot alongside Windows | **GPU:** NVIDIA | **Editor:** Neovim | **Filesystem:** Btrfs + Snapper

---

## 📋 Table of Contents

1. [Pre-Flight Checklist](#1-pre-flight-checklist)
2. [Prep Work in Windows](#2-prep-work-in-windows)
3. [Creating the Installation Media](#3-creating-the-installation-media)
4. [Booting & Installing Arch](#4-booting--installing-arch)
5. [Post-Install: The Dotfiles & Dev Tools](#5-post-install-the-dotfiles--dev-tools)
6. [Hyprland Deep-Dive](#6-hyprland-deep-dive)
7. [Developer Toolchain Setup](#7-developer-toolchain-setup)
8. [Maintenance & Daily Use](#8-maintenance--daily-use)

---

## 1. Pre-Flight Checklist

### What you'll need:
- ✅ A USB drive **≥ 4GB** (will be wiped)
- ✅ ~60GB+ free on your Windows drive (I'd recommend **120GB+** for a comfortable dev setup)
- ✅ Ethernet or reliable Wi-Fi (Arch install is terminal-based)
- ✅ About **2-3 hours** for the full install + config
- ✅ [Download the Arch ISO](https://archlinux.org/download/) now

### ⚠️ Save this first:
Before we start, **back up your Windows data**. Seriously. Dual booting is safe, but disk partitioning always carries risk.

---

## 2. Prep Work in Windows

Open **PowerShell as Administrator** and run these commands:

### 2.1 Disable Fast Startup (critical)
```powershell
powercfg /H off
```
This turns off Windows hibernation. **Windows Fast Startup locks the filesystem** and will corrupt your Arch install if left on.

### 2.2 Disable BitLocker (if on)
Check if BitLocker is running:
```powershell
manage-bde -status
```
If it's on, suspend it for now (you can re-enable after):
```powershell
manage-bde -protectors -disable C:
```

### 2.3 Shrink Your Windows Partition
1. Open **Disk Management** (`diskmgmt.msc`)
2. Right-click your Windows partition (usually `C:`)
3. Select **Shrink Volume**
4. Choose how much to shrink:
   - **Minimum for comfort:** 80GB
   - **Recommended:** 120–200GB
   - **Developer who containers everything:** 256GB
5. Click **Shrink**

You'll see **unallocated space** at the end of the disk. This is where Arch goes.

---

## 3. Creating the Installation Media

### 3.1 Download the ISO
Grab the latest from [archlinux.org/download](https://archlinux.org/download/) — pick a torrent or a nearby mirror.

### 3.2 Write to USB with Rufus
1. Download [Rufus](https://rufus.ie/)
2. Plug in your USB drive
3. Select the Arch ISO
4. **Partition scheme:** GPT
5. **Target system:** UEFI (non-CSM)
6. **File system:** FAT32
7. Click **Start** — when asked about writing in DD vs ISO mode, choose **DD mode**

### 3.3 Reboot & Boot from USB
1. Restart your PC
2. Enter BIOS/UEFI (usually **F2**, **Del**, **F12**, or **Esc** — watch the splash screen)
3. **Disable Secure Boot** (you can re-enable later with sbctl if you want)
4. Set USB as the first boot device
5. Save & Exit

---

## 4. Booting & Installing Arch

### 4.1 Verify Boot Mode
Once the Arch ISO boots, check you're in UEFI mode:
```bash
ls /sys/firmware/efi/efivars
```
If you see output → ✅ UEFI mode. If the directory doesn't exist → you're in BIOS mode, go back and fix your UEFI settings.

### 4.2 Connect to the Internet
**Ethernet:** Should work automatically.

**Wi-Fi** (use `iwctl`):
```bash
iwctl                          # Enter interactive mode
```
```bash
# Inside iwctl:
station wlan0 scan
station wlan0 get-networks     # Find your network
station wlan0 connect "YourNetworkName"
# Enter password when prompted
exit
```

**Verify:**
```bash
ping -c 3 archlinux.org
```

### 4.3 Update the System Clock
```bash
timedatectl set-ntp true
timedatectl status
```

### 4.4 Partition the Disk (the critical bit)

First, find your disk. It's usually `nvme0n1` (NVMe SSD) or `sda` (SATA SSD/HDD):
```bash
lsblk
```

Look for your Windows partitions (they'll have `C:`-like labels, or be NTFS). Identify the **unallocated space** at the end.

We'll use `gdisk` for partitioning. Replace `nvme0n1` with your device:

> **⚠️ IMPORTANT:** You will reuse your EXISTING Windows EFI partition — do NOT create a new one. We just need to add Linux partitions after it.

First, identify the existing EFI partition:
```bash
gdisk -l /dev/nvme0n1
```
Look for a partition with code `EF00` and size ~100MB. That's your existing Windows EFI — note its number (likely `1`).

Now create the Linux partitions:
```bash
gdisk /dev/nvme0n1
```

Inside `gdisk`:
```
p           # Print partition table — identify your partitions

# ⛔ DO NOT create a new EFI partition — use the existing Windows one

n           # New partition for Linux swap
            # First sector: (press Enter for default)
            # Last sector: +16G   (16GB swap)
            # Code: 8200

n           # New partition for Linux root
            # First sector: (press Enter for default)
            # Last sector: (press Enter to use all remaining space)
            # Code: 8300

w           # Write changes
Y           # Confirm
```

**Verify the layout:**
```bash
gdisk -l /dev/nvme0n1
```
You should see something like:
```
Number  Size     Code  Name
1       100M     EF00  EFI System Partition    ← Windows EFI (DON'T FORMAT)
2        ~500G   0700  Microsoft basic data   ← Windows C:\
3        ~600M    2700  Microsoft recovery    ← Recovery (ignore)
4       16G      8200  Linux swap             ← NEW
5       ~150G    8300  Linux root             ← NEW
```

**Verify partitions:**
```bash
lsblk
```

You should see something like:
```
nvme0n1
├── nvme0n1p1    (Windows EFI — vfat, 100MB)
├── nvme0n1p2    (Windows C:\ — probably not listed here as a mount)
├── nvme0n1p3    (Windows recovery — ignore)
├── nvme0n1p4    (NEW: Linux swap — 16G)
└── nvme0n1p5    (NEW: Linux root — the rest)
```

### 4.5 Format the Partitions

```bash
# ⛔ SKIP THIS — Do NOT format your Windows EFI partition!
# mkfs.fat -F32 /dev/nvme0n1p1   ← DO NOT RUN THIS

# Format swap (use your partition number from gdisk)
mkswap /dev/nvme0n1p4
swapon /dev/nvme0n1p4

# Format root as Btrfs (use your partition number from gdisk)
mkfs.btrfs -f /dev/nvme0n1p5
```

### 4.6 Create Btrfs Subvolumes

```bash
# Mount the root partition temporarily
mount /dev/nvme0n1p5 /mnt

# Create subvolumes (the @ naming convention is for Snapper compatibility)
btrfs subvolume create /mnt/@           # Root
btrfs subvolume create /mnt/@home       # Home
btrfs subvolume create /mnt/@snapshots  # Snapshots
btrfs subvolume create /mnt/@var        # Variable data (logs, caches)
btrfs subvolume create /mnt/@cache      # Package cache

# Unmount
umount /mnt
```

### 4.7 Mount Everything

```bash
# Mount root with compression
mount -o compress=zstd:1,subvol=@ /dev/nvme0n1p5 /mnt

# Create mount points
mkdir -p /mnt/{home,.snapshots,var,cache}
mkdir -p /mnt/boot

# Mount subvolumes
mount -o compress=zstd:1,subvol=@home /dev/nvme0n1p5 /mnt/home
mount -o compress=zstd:1,subvol=@snapshots /dev/nvme0n1p5 /mnt/.snapshots
mount -o compress=zstd:1,subvol=@var /dev/nvme0n1p5 /mnt/var
mount -o compress=zstd:1,subvol=@cache /dev/nvme0n1p5 /mnt/cache

# Mount existing Windows EFI partition (use your actual ESP partition number from gdisk)
# The Windows EFI partition is typically partition 1 (nvme0n1p1)
mount /dev/nvme0n1p1 /mnt/boot
```

### 4.8 Install the Base System

```bash
# Install base packages + linux-zen kernel (optimized for desktop)
pacstrap /mnt base base-devel linux-zen linux-zen-headers linux-firmware \
    btrfs-progs git neovim networkmanager sudo zsh

# 🔍 Check your CPU and install the correct microcode:
# Intel CPUs: install intel-ucode
# AMD CPUs:   install amd-ucode
#
# Run ONE of these:
pacstrap /mnt intel-ucode   # ← If you have an Intel CPU
# pacstrap /mnt amd-ucode   # ← If you have an AMD CPU (uncomment this line)
```

> **💡 CPU microcode:** Intel users install `intel-ucode`, AMD users install `amd-ucode`. **You must pick the right one for your CPU.**

### 4.9 Generate fstab

```bash
genfstab -U /mnt >> /mnt/etc/fstab
```

**Verify the fstab:**
```bash
cat /mnt/etc/fstab
```
Make sure all your Btrfs subvolumes and the EFI partition are listed.

### 4.10 Chroot into Your New System

```bash
arch-chroot /mnt
```

### 4.11 Set Time Zone & Locale

```bash
# Set timezone — replace with yours
ln -sf /usr/share/zoneinfo/America/New_York /etc/localtime

# Generate /etc/adjtime
hwclock --systohc

# Edit locale.gen — uncomment en_US.UTF-8
sed -i 's/^#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
locale-gen

echo "LANG=en_US.UTF-8" > /etc/locale.conf
echo "archbox" > /etc/hostname   # Change "archbox" to your hostname
```

### 4.12 Configure Hosts

```bash
cat > /etc/hosts << EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   archbox.localdomain archbox
EOF
```

### 4.13 Set Root Password & Create User

```bash
passwd        # Set root password (make it strong)

# Create your user — replace "demetrius" with your username
useradd -m -G wheel,audio,video,storage -s /bin/zsh demetrius
passwd demetrius    # Set your password
```

### 4.14 Configure Sudo

```bash
EDITOR=nvim visudo
```

Uncomment this line:
```
%wheel ALL=(ALL:ALL) ALL
```

### 4.15 NVIDIA-Specific Setup (critical!)

```bash
# Install NVIDIA drivers (dkms variant for custom kernel)
pacman -S nvidia-dkms nvidia-utils nvidia-settings

# VA-API hardware acceleration (AUR package — install after reboot)
# paru -S libva-nvidia-driver-git

# Add NVIDIA modules to mkinitcpio
sed -i 's/MODULES=()/MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)/' /etc/mkinitcpio.conf
```

Then regenerate the initramfs:
```bash
mkinitcpio -P
```

> **Note:** `libva-nvidia-driver-git` is an AUR package. Install it after first boot with `paru -S libva-nvidia-driver-git`.

### 4.16 Install & Configure Bootloader (systemd-boot)

```bash
bootctl install
```

> **⚠️ Determine your root partition UUID first:**
> ```bash
> blkid -s UUID -o value /dev/nvme0n1p5
> ```
> Copy that UUID — you'll need it below.

Create the boot entry (replace `ROOT_UUID` with the UUID you just got, and `intel-ucode` or `amd-ucode` with your CPU's microcode):

**Intel CPU:**
```bash
cat > /boot/loader/entries/arch.conf << EOF
title   Arch Linux (Zen)
linux   /vmlinuz-linux-zen
initrd  /intel-ucode.img
initrd  /initramfs-linux-zen.img
options root=UUID=ROOT_UUID rootflags=subvol=@ rw nvidia_drm.modeset=1 nvidia_drm.fbdev=1
EOF
```

**AMD CPU:**
```bash
cat > /boot/loader/entries/arch.conf << EOF
title   Arch Linux (Zen)
linux   /vmlinuz-linux-zen
initrd  /amd-ucode.img
initrd  /initramfs-linux-zen.img
options root=UUID=ROOT_UUID rootflags=subvol=@ rw nvidia_drm.modeset=1 nvidia_drm.fbdev=1
EOF
```

> **💡 Replace `ROOT_UUID`** with the actual UUID from `blkid` above. Using UUID ensures the boot entry survives partition renumbering.

Set the default loader config:
```bash
cat > /boot/loader/loader.conf << EOF
default arch.conf
timeout 4
console-mode max
editor no
EOF
```

> **⚠️ Windows dual boot:** systemd-boot will auto-detect Windows and add it to the menu. You can verify with `bootctl list`.

### 4.17 Enable Essential Services

```bash
systemctl enable NetworkManager
systemctl enable fstrim.timer    # For SSD TRIM
```

### 4.18 Exit & Reboot

```bash
exit                    # Exit chroot
umount -R /mnt          # Unmount everything
reboot                  # Remove USB when prompted
```

**If you see a boot menu with both Arch and Windows → 🎉 it worked!**

If not, reboot into the USB, chroot back in, and run:
```bash
bootctl list            # Check entries
bootctl update          # Reinstall systemd-boot
```

---

## 5. Post-Install: The Dotfiles & Dev Tools

You're now in your fresh Arch system. Let's make it usable.

### 5.1 Connect to the Internet

```bash
sudo nmcli device wifi list
sudo nmcli device wifi connect "YourWiFi" password "YourPassword"
```

### 5.2 Install Paru (AUR Helper)

```bash
cd /tmp
git clone https://aur.archlinux.org/paru-bin.git
cd paru-bin
makepkg -si
```

### 5.3 Run the Setup Script

I've created a **`post-install.sh`** script that automates everything below. Copy it from the USB or download it:

```bash
# From your USB stick (if you copied the arch-setup folder there)
sudo mount /dev/sdb1 /mnt/usb    # Adjust device name
cp /mnt/usb/post-install.sh ~/
chmod +x ~/post-install.sh
./post-install.sh
```

Or, **download from a URL** if you host it somewhere.

### 5.4 What the Script Installs

The script will: *(or do these manually)*

**Desktop (Hyprland ecosystem):**
```
hyprland hyprpaper hyprlock hypridle waybar rofi-wayland
swaync mako kitty dunst polkit-kde-agent
qt5-wayland qt6-wayland xdg-desktop-portal-hyprland
```

**Development tools:**
```
neovim nodejs npm yarn python python-pip
rust go docker docker-compose
lazygit lazydocker bruno
postgresql redis
gh     # GitHub CLI
```

**Aesthetics:**
```
catppuccin-gtk-theme-macchiato ttf-jetbrains-mono-nerd
ttf-firacode-nerd noto-fonts-emoji
papirus-icon-theme
```

**Fonts are critical for the aesthetic** — icons in Waybar, status bars, and Neovim all depend on Nerd Fonts.

### 5.5 Apply Dotfiles

Copy the dotfiles from this repo:

```bash
# Clone your dotfiles
git clone https://github.com/yourusername/dotfiles ~/dotfiles
# OR copy from USB/this directory

# Apply configs
mkdir -p ~/.config
for dir in hypr waybar kitty rofi swaync nvim wlogout; do
    cp -r ~/dotfiles/config/$dir ~/.config/
done

# Shell configs
cp ~/dotfiles/config/starship.toml ~/.config/starship.toml
cp ~/dotfiles/.zshrc ~/

# Make wallpaper script executable
chmod +x ~/.config/hypr/scripts/random-wallpaper.sh
```

### 5.6 Start Hyprland

```bash
# From the TTY login
Hyprland
```

If you get a black screen or no display — the NVIDIA config is probably wrong. Drop to a TTY with `Ctrl+Alt+F2`, fix `/etc/mkinitcpio.conf` and `/boot/loader/entries/arch.conf`, then `mkinitcpio -P && reboot`.

---

## 6. Hyprland Deep-Dive

### 6.1 Keybindings (From My Config)

| Keybind | Action |
|---------|--------|
| `SUPER+Return` | Open terminal (Kitty) |
| `SUPER+Q` | Close focused window |
| `SUPER+D` | App launcher (Rofi) |
| `SUPER+E` | File manager (Thunar) |
| `SUPER+F` | Toggle fullscreen |
| `SUPER+Space` | Toggle floating |
| `SUPER+Shift+Space` | Pin window (always on top) |
| `SUPER+1-9` | Switch workspace |
| `SUPER+Shift+1-9` | Move window to workspace |
| `SUPER+Tab` | Cycle through windows |
| `SUPER+W` | Open browser (Brave/Firefox) |
| `SUPER+L` | Lock screen (Hyprlock) |
| `SUPER+Shift+E` | Exit Hyprland |
| `SUPER+Print` | Screenshot region (Grimblast) |
| `SUPER+↑↓←→` | Move focus |
| `SUPER+Shift+↑↓←→` | Move window |
| `Ctrl+Alt+Delete` | Logout menu (Wlogout) |

### 6.2 Workspace Organization

I use a **smart workspace** layout:
- **WS 1:** Browser / general
- **WS 2:** Code (Neovim)
- **WS 3:** Terminal (servers, Docker)
- **WS 4:** Communication (Slack, Discord)
- **WS 5:** Music / media
- **WS 6+:** Project-specific workspaces

### 6.3 NVIDIA Troubleshooting

**If Hyprland doesn't start:**
1. `Ctrl+Alt+F2` to get to a TTY
2. Check the logs: `cat ~/.local/share/hyprland/hyprland.log | grep -i error`
3. Most common fixes:
   - Add `env = WLR_NO_HARDWARE_CURSORS,1` in hyprland.conf
   - Make sure `nvidia_drm.modeset=1` is in kernel params
   - Install `nvidia-dkms` (not regular `nvidia`)

---

## 7. Developer Toolchain Setup

### 7.1 Neovim Config
The config in this repo sets up a minimal but powerful Neovim:
- Lazy.nvim as plugin manager
- Mason for LSP servers
- Telescope for fuzzy finding
- Treesitter for syntax highlighting
- Catppuccin theme matching the rest of the system

**Install LSP servers:**
```bash
# Inside Neovim:
:MasonInstall lua-language-server pyright typescript-language-server
               rust-analyzer gopls bash-language-server
```

### 7.2 Docker

```bash
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
# Log out and back in for group to take effect
```

### 7.3 Git Configuration

```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global fetch.prune true
```

### 7.4 Databases (via Docker)

```bash
# PostgreSQL
docker run -d --name postgres -e POSTGRES_PASSWORD=dev -p 5432:5432 postgres:16

# Redis
docker run -d --name redis -p 6379:6379 redis:7

# These are aliased in .zshrc as `db-up` and `db-down`
```

### 7.5 Flutter (if needed)

```bash
# Install from AUR
paru -S flutter

# Run once to set up
flutter config --enable-web --enable-linux-desktop

# Additional Android build deps
paru -S android-sdk android-sdk-platform-tools android-platform
```

### 7.6 AI/ML Stack (if needed)

```bash
# Conda alternative: Micromamba (much faster)
paru -S micromamba-bin
micromamba shell init -s zsh

# PyTorch with CUDA
micromamba install pytorch torchvision torchaudio pytorch-cuda=12.1 -c pytorch -c nvidia
```

---

## 8. Maintenance & Daily Use

### 8.1 System Updates
```bash
# The Arch way — update everything
paru

# Or the safe way — see what's happening
paru -Syu
```

### 8.2 Snapper (System Snapshots)

```bash
# Enable automatic snapshots
sudo systemctl enable --now snapper-timeline.timer
sudo systemctl enable --now snapper-cleanup.timer

# List snapshots
sudo snapper -c root list

# Rollback
sudo snapper -c root undochange 5..0   # Undo changes from snapshot 5 to now
```

### 8.3 Backing Up Dotfiles

I recommend version-controlling your dotfiles:
```bash
cd ~/dotfiles
git init
git add .
git commit -m "Initial dotfiles"
git remote add origin <your-repo-url>
git push -u origin main
```

### 8.4 Useful Aliases (from .zshrc)

```bash
alias update='paru -Syu'
alias cleanup='paru -Sc'                    # Clear package cache
alias db-up='docker start postgres redis'
alias db-down='docker stop postgres redis'
alias nv='nvim'
alias lg='lazygit'
alias cat='bat'                              # Bat = cat with syntax highlighting
alias ls='eza -la --icons'                   # Eza = modern ls with icons
alias grep='rg'                              # Ripgrep = fast grep
alias top='btm'                              # Bottom = modern htop
```

---

## 🎉 You're Done!

You now have:
- ✅ **Arch Linux** dual-booted with Windows
- ✅ **Hyprland** — the most aesthetic Wayland compositor
- ✅ **NVIDIA** properly configured
- ✅ **Btrfs** with compression + snapshots
- ✅ **Full developer environment** — Neovim, Docker, Node, Rust, Go, Python
- ✅ **A gorgeous desktop** with Catppuccin theming throughout

### Setup GitHub Copilot in Neovim (optional)
```bash
# Start Neovim and run:
# :Copilot auth
# Then sign in with GitHub when prompted
```

### Authenticate with GitHub CLI
```bash
gh auth login
# Follow the prompts to authenticate
```

**What next?**
- Explore Hyprland by reading the [Wiki](https://wiki.hyprland.org/)
- Tweak the dotfiles to your taste
- Join r/unixporn for inspiration
- Check out [Arch Wiki](https://wiki.archlinux.org/) for any specific package questions

---

> **Pro tip for the first week:** Keep a TTY open with `journalctl -f` to watch system logs as you learn. And `Ctrl+Alt+F2` is your emergency exit if Hyprland crashes.
