#!/bin/bash
# install.sh — make a fresh Arch install look and work like the main laptop.
#
#   git clone git@github.com:Jay-N7/Arch-linux-dotfiles.git ~/Desktop/arch_dotfiles
#   ~/Desktop/arch_dotfiles/install.sh                  # everything
#   ~/Desktop/arch_dotfiles/install.sh --configs-only   # just copy configs, no sudo
#
# Run as your normal user (not with sudo); it asks for your password when needed.
# Anything it overwrites is first copied to ~/.dotfiles-backup-<date>/.
# Safe to run again: packages use --needed, and configs are just copied over again.

set -e

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

DO_SYSTEM=true
case "$1" in
    "")             ;;
    --configs-only) DO_SYSTEM=false ;;
    *)              echo "usage: $(basename "$0") [--configs-only]"; exit 1 ;;
esac

[ "$EUID" -eq 0 ] && { echo "Run this as your normal user, not with sudo."; exit 1; }

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

# ---------------------------------------------------------------------
# What goes where (keep in sync with scripts/update_arch_repo.sh)
# ---------------------------------------------------------------------
# repo/<name>  ->  ~/.config/<name>
CONFIG_DIRS=(hypr kitty nvim waybar wlogout rofi swaync fastfetch
             gtk-3.0 gtk-4.0 nwg-look btop glow yazi qutebrowser autostart pacman)

# "repo path|destination"
FILES=(
    "starship.toml|$HOME/.config/starship.toml"
    "mimeapps.list|$HOME/.config/mimeapps.list"
    "pavucontrol.ini|$HOME/.config/pavucontrol.ini"
    ".bashrc|$HOME/.bashrc"
    ".bash_profile|$HOME/.bash_profile"
    "codex/config.toml|$HOME/.codex/config.toml"
)
DIRS=(
    "scripts|$HOME/scripts"
    "applications|$HOME/.local/share/applications"
    "icons|$HOME/.local/share/icons"
)

# back up an existing file/dir (keeping its path under $HOME), then replace it
backup() {
    [ -e "$1" ] || [ -L "$1" ] || return 0
    local rel="${1#$HOME/}"
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$1" "$BACKUP/$rel"
}

# =====================================================================
# 1. Packages
# =====================================================================
if $DO_SYSTEM; then
    say "Packages (official repos)"
    sudo -v

    # Intel-only packages are skipped on non-Intel machines
    INTEL_ONLY='^(intel-ucode|intel-media-driver|libva-intel-driver|vulkan-intel|vpl-gpu-rt|libvpl)$'
    if grep -q GenuineIntel /proc/cpuinfo; then
        pkgs=$(cat "$REPO/pkglist_repo.txt")
    else
        echo "Not an Intel CPU: skipping Intel drivers/microcode."
        pkgs=$(grep -Ev "$INTEL_ONLY" "$REPO/pkglist_repo.txt")
    fi
    # only ask pacman for packages that still exist in the repos
    avail=$(comm -12 <(echo "$pkgs" | sort -u) <(pacman -Slq | sort -u))
    missing=$(comm -23 <(echo "$pkgs" | sort -u) <(echo "$avail"))
    [ -n "$missing" ] && echo "Not in repos any more, skipped: $(echo $missing)"
    sudo pacman -Syu --needed --noconfirm $avail

    say "Packages (AUR)"
    if ! command -v yay >/dev/null; then
        tmp=$(mktemp -d)
        git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi
    aur=$(grep -Ev '^(yay|yay-bin)$' "$REPO/pkglist_aur.txt" || true)
    [ -n "$aur" ] && yay -S --needed --noconfirm $aur

    # Codex CLI (used by the Super+A ask-AI popup)
    if ! command -v codex >/dev/null; then
        say "Codex CLI"
        sudo npm install -g @openai/codex || echo "Codex install failed; Super+A won't work until it's installed."
    fi
fi

# =====================================================================
# 2. Configs (no sudo)
# =====================================================================
say "Configs (old versions backed up to $BACKUP)"

for d in "${CONFIG_DIRS[@]}"; do
    [ -d "$REPO/$d" ] || continue
    dst="$HOME/.config/$d"
    backup "$dst"
    mkdir -p "$dst"
    rsync -a --delete "$REPO/$d/" "$dst/"
    echo "  ~/.config/$d"
done

for m in "${DIRS[@]}"; do
    src="$REPO/${m%%|*}"; dst="${m#*|}"
    [ -d "$src" ] || continue
    backup "$dst"
    mkdir -p "$dst"
    rsync -a --delete "$src/" "$dst/"
    echo "  ${dst/#$HOME/\~}"
done

for m in "${FILES[@]}"; do
    src="$REPO/${m%%|*}"; dst="${m#*|}"
    [ -f "$src" ] || continue
    backup "$dst"
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "  ${dst/#$HOME/\~}"
done

# make sure every script is executable
chmod +x "$HOME"/scripts/*.sh "$HOME"/.config/waybar/scripts/* \
         "$HOME"/.config/rofi/scripts/* "$HOME"/.config/rofi/spotlight \
         "$HOME"/.config/rofi/alttab 2>/dev/null || true

# folders the scripts and keybinds expect
mkdir -p "$HOME/Downloads/wallpapers" "$HOME/Downloads/taildrop" \
         "$HOME/Desktop/Screenshots" "$HOME/.cache"

# GTK dark theme + icons for apps that read gsettings instead of settings.ini
if command -v gsettings >/dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'   2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Adwaita-purple' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
fi

# Neovim plugins, pinned to the versions in lazy-lock.json
if command -v nvim >/dev/null; then
    say "Neovim plugins"
    nvim --headless "+Lazy! restore" +qa 2>/dev/null || echo "  (will install on first nvim launch instead)"
fi

# =====================================================================
# 3. System config and services
# =====================================================================
if $DO_SYSTEM; then
    say "System config"
    sudo install -Dm644 "$REPO/system/etc/tlp.d/01-battery-max.conf" /etc/tlp.d/01-battery-max.conf
    sudo install -Dm644 "$REPO/system/etc/systemd/zram-generator.conf" /etc/systemd/zram-generator.conf

    # pacman: colour + parallel downloads
    sudo sed -i -e 's/^#Color$/Color/' \
                -e 's/^#ParallelDownloads.*/ParallelDownloads = 5/' /etc/pacman.conf

    say "Services"
    svc_on() { systemctl list-unit-files "$1" >/dev/null 2>&1 && sudo systemctl enable "$1" >/dev/null 2>&1 \
               && echo "  enabled $1" || echo "  skip $1 (not installed)"; }

    # TLP (with tlp-pd) replaces power-profiles-daemon
    sudo systemctl mask power-profiles-daemon.service >/dev/null 2>&1 || true
    for s in NetworkManager.service bluetooth.service cups.socket tailscaled.service \
             systemd-timesyncd.service tlp.service tlp-pd.service ufw.service; do
        svc_on "$s"
    done

    # ly login screen on tty1 (replaces the plain tty login there)
    if [ -f /usr/lib/systemd/system/ly@.service ]; then
        sudo systemctl disable getty@tty1.service >/dev/null 2>&1 || true
        sudo systemctl enable ly@tty1.service >/dev/null 2>&1 && echo "  enabled ly@tty1.service"
    fi

    # firewall: block incoming, allow outgoing
    if command -v ufw >/dev/null; then
        sudo ufw default deny incoming >/dev/null
        sudo ufw default allow outgoing >/dev/null
        sudo ufw --force enable >/dev/null && echo "  ufw on"
    fi

    # snapshots only make sense on btrfs with snapper configured (see notes below)
    if [ "$(findmnt -no FSTYPE /)" = btrfs ] && [ -f /etc/snapper/configs/root ]; then
        svc_on snapper-cleanup.timer
        svc_on grub-btrfsd.service
        sudo systemctl mask snapper-timeline.timer >/dev/null 2>&1 || true   # no hourly snapshots
    fi
fi

# =====================================================================
# Done
# =====================================================================
say "Done"
[ -d "$BACKUP" ] && echo "Old configs: $BACKUP"
echo
echo "Still to do by hand:"
if [ -z "$(ls -A "$HOME/Downloads/wallpapers" 2>/dev/null)" ]; then
    echo "  - Wallpapers aren't in the repo (91 MB). Copy them from the other laptop:"
    echo "      rsync -a archer@<other-laptop>:Downloads/wallpapers/ ~/Downloads/wallpapers/"
fi
echo "  - Log in again: codex login, tailscale up, gh auth login, Nextcloud, browsers."
echo "  - git config --global user.name / user.email (not in the repo)."
if [ "$REPO" != "$HOME/Desktop/arch_dotfiles" ]; then
    echo "  - update_arch_repo.sh expects the repo at ~/Desktop/arch_dotfiles (it's at $REPO)."
fi
$DO_SYSTEM && echo "  - Reboot so ly, TLP, zram and the firewall all start cleanly."
command -v hyprctl >/dev/null && [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && hyprctl reload >/dev/null && echo "(Hyprland reloaded)"
exit 0
