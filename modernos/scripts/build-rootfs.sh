#!/bin/bash
# ModernOS RootFS Build Script
set -e

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ROOTFS="$BUILD_DIR/build/rootfs"
LOG_FILE="$BUILD_DIR/build/logs/rootfs-build.log"
ARCH="amd64"
SUITE="stable"

mkdir -p "$BUILD_DIR/build/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "🔨 Starting rootfs build..."

if [ -d "$ROOTFS" ]; then
    log "⚠️  Removing existing rootfs..."
    rm -rf "$ROOTFS"
fi

mkdir -p "$ROOTFS"

log "📦 Creating base system with debootstrap..."
debootstrap --arch=$ARCH $SUITE "$ROOTFS" http://deb.debian.org/debian/

log "⚙️ Configuring basic system..."

# Mount virtual filesystems
mount -t proc proc "$ROOTFS/proc"
mount -t sysfs sysfs "$ROOTFS/sys"
mount -t devtmpfs devtmpfs "$ROOTFS/dev"
mount --bind /dev/pts "$ROOTFS/dev/pts"

# Set hostname
echo "modernos" > "$ROOTFS/etc/hostname"

# Configure sources.list
cat > "$ROOTFS/etc/apt/sources.list" << SOURCES
deb http://deb.debian.org/debian $SUITE main contrib non-free non-free-firmware
deb http://deb.debian.org/debian $SUITE-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security $SUITE-security main contrib non-free non-free-firmware
SOURCES

# Install essential packages
log "📦 Installing essential packages..."
chroot "$ROOTFS" apt-get update
chroot "$ROOTFS" apt-get install -y \
    systemd systemd-resolved systemd-networkd \
    dbus polkit udisks2 upower \
    bash zsh coreutils util-linux procps psmisc \
    grep sed awk find xargs curl wget git \
    openssh-client openssh-server sudo shadow \
    ca-certificates locales tzdata \
    less vim nano tar gzip bzip2 xz zip unzip \
    htop tree which file \
    iproute2 iputils-ping net-tools \
    wireless-tools wpasupplicant network-manager \
    bluez cups-filters avahi-daemon nfs-common fuse3 \
    mesa-utils libgl1-mesa-dri \
    fontconfig fonts-liberation \
    xdg-utils xdg-user-dirs shared-mime-info \
    glib2.0 libgtk-4-1 \
    firefox-esr mpv thunar alacritty \
    grub-efi-amd64 shim-signed \
    --no-install-recommends

log "⚙️ Configuring system services..."

# Enable essential services
chroot "$ROOTFS" systemctl enable systemd-networkd
chroot "$ROOTFS" systemctl enable systemd-resolved
chroot "$ROOTFS" systemctl enable dbus
chroot "$ROOTFS" systemctl enable ssh

# Configure locale
echo "en_US.UTF-8 UTF-8" >> "$ROOTFS/etc/locale.gen"
chroot "$ROOTFS" locale-gen

# Set timezone
echo "America/New_York" > "$ROOTFS/etc/timezone"
chroot "$ROOTFS" dpkg-reconfigure -f noninteractive tzdata

# Create default user
chroot "$ROOTFS" useradd -m -s /bin/bash -G sudo wheel user
echo "user:user" | chroot "$ROOTFS" chpasswd

# Cleanup
log "🧹 Cleaning up..."
chroot "$ROOTFS" apt-get clean
chroot "$ROOTFS" apt-get autoremove -y

# Unmount filesystems
umount "$ROOTFS/dev/pts"
umount "$ROOTFS/dev"
umount "$ROOTFS/sys"
umount "$ROOTFS/proc"

log "✅ RootFS build completed successfully!"
log "RootFS location: $ROOTFS"
