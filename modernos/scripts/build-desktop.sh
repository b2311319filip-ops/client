#!/bin/bash
# ModernOS Desktop Build Script
set -e

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOTFS="$BUILD_DIR/build/rootfs"
LOG_FILE="$BUILD_DIR/build/logs/desktop-build.log"

mkdir -p "$BUILD_DIR/build/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "🔨 Starting desktop environment build..."

# Mount filesystems if not already mounted
if ! mountpoint -q "$ROOTFS/proc"; then
    mount -t proc proc "$ROOTFS/proc"
    mount -t sysfs sysfs "$ROOTFS/sys"
    mount -t devtmpfs devtmpfs "$ROOTFS/dev"
    mount --bind /dev/pts "$ROOTFS/dev/pts"
fi

log "📦 Installing desktop packages..."
chroot "$ROOTFS" apt-get update
chroot "$ROOTFS" apt-get install -y \
    wayland libwayland-dev wayland-protocols \
    xwayland \
    mesa-vulkan-drivers vulkan-tools \
    pipewire pipewire-pulse wireplumber alsa-utils \
    gtk4 libgtk-4-dev libadwaita-1-dev \
    adwaita-icon-theme papirus-icon-theme \
    gnome-themes-extra \
    mutter gnome-shell gnome-session \
    gdm3 \
    nautilus gedit gnome-terminal \
    gnome-control-center gnome-tweaks \
    dconf-editor gsettings-desktop-schemas \
    --no-install-recommends

log "⚙️ Configuring desktop environment..."

# Create ModernOS configuration directories
chroot "$ROOTFS" mkdir -p /etc/modernos
chroot "$ROOTFS" mkdir -p /usr/share/modernos
chroot "$ROOTFS" mkdir -p /usr/share/modernos/themes
chroot "$ROOTFS" mkdir -p /usr/share/modernos/wallpapers

# Copy desktop source files
if [ -d "$BUILD_DIR/src/desktop" ]; then
    log "📦 Copying desktop source files..."
    cp -r "$BUILD_DIR/src/desktop" "$ROOTFS/usr/src/"
fi

# Configure default theme
cat > "$ROOTFS/etc/modernos/theme.conf" << THEME
[theme]
name=ModernOS
variant=default
accent_color=#6750A4
dark_mode=false
THEME

# Set up autostart
mkdir -p "$ROOTFS/etc/skel/.config/autostart"

log "🧹 Cleaning up..."
chroot "$ROOTFS" apt-get clean
chroot "$ROOTFS" apt-get autoremove -y

# Unmount filesystems
umount "$ROOTFS/dev/pts" 2>/dev/null || true
umount "$ROOTFS/dev" 2>/dev/null || true
umount "$ROOTFS/sys" 2>/dev/null || true
umount "$ROOTFS/proc" 2>/dev/null || true

log "✅ Desktop environment build completed!"
