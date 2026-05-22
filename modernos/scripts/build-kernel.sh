#!/bin/bash
# ModernOS Kernel Build Script
set -e

KERNEL_VERSION="6.6.0"
KERNEL_URL="https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-${KERNEL_VERSION}.tar.xz"
BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
KERNEL_DIR="$BUILD_DIR/build/tmp/linux-$KERNEL_VERSION"
LOG_FILE="$BUILD_DIR/build/logs/kernel-build.log"

mkdir -p "$BUILD_DIR/build/logs"
mkdir -p "$BUILD_DIR/build/rootfs/boot"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "🔨 Starting kernel build..."
log "Kernel version: $KERNEL_VERSION"

if [ ! -f "$BUILD_DIR/build/tmp/linux-$KERNEL_VERSION.tar.xz" ]; then
    log "📥 Downloading kernel source..."
    wget -c "$KERNEL_URL" -O "$BUILD_DIR/build/tmp/linux-$KERNEL_VERSION.tar.xz"
fi

if [ ! -d "$KERNEL_DIR" ]; then
    log "📦 Extracting kernel source..."
    tar -xf "$BUILD_DIR/build/tmp/linux-$KERNEL_VERSION.tar.xz" -C "$BUILD_DIR/build/tmp/"
fi

cd "$KERNEL_DIR"

if [ ! -f ".config" ]; then
    log "⚙️ Configuring kernel..."
    cp "$BUILD_DIR/config/kernel/.config" .config 2>/dev/null || make defconfig
    make olddefconfig
fi

log "🔧 Compiling kernel (using $(nproc) cores)..."
make -j$(nproc)

log "📦 Installing kernel modules..."
make INSTALL_MOD_PATH="$BUILD_DIR/build/rootfs" modules_install

log "📦 Installing kernel..."
cp arch/x86/boot/bzImage "$BUILD_DIR/build/rootfs/boot/vmlinuz-modernos"
cp System.map "$BUILD_DIR/build/rootfs/boot/System.map-modernos"
cp .config "$BUILD_DIR/build/rootfs/boot/config-modernos"

log "📦 Creating initramfs..."
mkdir -p "$BUILD_DIR/build/rootfs/initramfs"
cd "$BUILD_DIR/build/rootfs/initramfs"
mkdir -p bin sbin etc usr/bin usr/sbin proc sys dev tmp root
echo '#!/bin/busybox sh' > init
echo 'mount -t proc proc /proc' >> init
echo 'mount -t sysfs sysfs /sys' >> init
echo 'mount -t devtmpfs devtmpfs /dev' >> init
echo 'exec switch_root /newroot /sbin/init' >> init
chmod +x init

cd "$BUILD_DIR/build/rootfs"
find initramfs | cpio -H newc -o | gzip > "$BUILD_DIR/build/rootfs/boot/initramfs-modernos.img"

log "✅ Kernel build completed successfully!"
log "Kernel image: $BUILD_DIR/build/rootfs/boot/vmlinuz-modernos"
log "Initramfs: $BUILD_DIR/build/rootfs/boot/initramfs-modernos.img"
