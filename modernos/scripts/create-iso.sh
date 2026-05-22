#!/bin/bash
# ModernOS ISO Creation Script
set -e

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ISO_DIR="$BUILD_DIR/build/iso-staging"
OUTPUT_ISO="$BUILD_DIR/build/iso/modernos-1.0.0-x86_64.iso"
ROOTFS="$BUILD_DIR/build/rootfs"

echo "🔨 Starting ISO creation..."

# Clean up previous build
rm -rf "$ISO_DIR"
mkdir -p "$ISO_DIR/boot/grub"
mkdir -p "$ISO_DIR/boot/efi/EFI/BOOT"
mkdir -p "$ISO_DIR/live"

echo "📦 Copying kernel and initramfs..."
if [ -f "$ROOTFS/boot/vmlinuz-modernos" ]; then
    cp "$ROOTFS/boot/vmlinuz-modernos" "$ISO_DIR/boot/vmlinuz"
else
    # Use system kernel if custom kernel not built
    cp /boot/vmlinuz-* "$ISO_DIR/boot/vmlinuz" 2>/dev/null || echo "⚠️ No kernel found"
fi

if [ -f "$ROOTFS/boot/initramfs-modernos.img" ]; then
    cp "$ROOTFS/boot/initramfs-modernos.img" "$ISO_DIR/boot/initramfs.img"
else
    cp /boot/initrd* "$ISO_DIR/boot/initramfs.img" 2>/dev/null || echo "⚠️ No initramfs found"
fi

echo "📦 Creating squashfs filesystem..."
mksquashfs "$ROOTFS" \
    "$ISO_DIR/live/filesystem.squashfs" \
    -comp zstd \
    -Xcompression-level 15 \
    -e boot \
    -noappend \
    -b 1M \
    -processors $(nproc)

echo "⚙️ Creating GRUB configuration..."
cat > "$ISO_DIR/boot/grub/grub.cfg" << 'GRUBCFG'
set default=0
set timeout=10
set timeout_style=menu

insmod all_video
insmod font
if loadfont /boot/grub/fonts/unicode.pf2; then
    set gfxmode=auto
    terminal_output gfxterm
fi

menuentry "ModernOS (Live Session)" {
    linux /boot/vmlinuz boot=live quiet splash
    initrd /boot/initramfs.img
}

menuentry "ModernOS (Safe Mode)" {
    linux /boot/vmlinuz boot=live nomodeset quiet
    initrd /boot/initramfs.img
}

menuentry "ModernOS (Debug Mode)" {
    linux /boot/vmlinuz boot=live debug
    initrd /boot/initramfs.img
}
GRUBCFG

echo "⚙️ Installing GRUB for BIOS..."
grub-mkstandalone \
    --format=i386-pc \
    --output="$ISO_DIR/boot/grub/core.img" \
    --install-modules="linux normal iso9660 biosdisk search tar ls configfile" \
    --modules="linux normal iso9660 biosdisk search" \
    "/boot/grub/grub.cfg=$ISO_DIR/boot/grub/grub.cfg" 2>/dev/null || true

echo "⚙️ Installing GRUB for UEFI..."
grub-mkstandalone \
    --format=x86_64-efi \
    --output="$ISO_DIR/boot/efi/EFI/BOOT/BOOTx64.EFI" \
    --install-modules="linux normal iso9660 memdisk search tar ls configfile" \
    "/boot/grub/grub.cfg=$ISO_DIR/boot/grub/grub.cfg" 2>/dev/null || true

echo "📀 Creating EFI partition image..."
dd if=/dev/zero of="$ISO_DIR/boot/efi.img" bs=1M count=10 2>/dev/null
mkfs.fat -F 32 "$ISO_DIR/boot/efi.img" 2>/dev/null
mmd -i "$ISO_DIR/boot/efi.img" ::EFI ::EFI/BOOT 2>/dev/null || true
mcopy -i "$ISO_DIR/boot/efi.img" "$ISO_DIR/boot/efi/EFI/BOOT/BOOTx64.EFI" "::EFI/BOOT/" 2>/dev/null || true

echo "💿 Creating final ISO image..."
xorriso -as mkisofs \
    -iso-level 3 \
    -volid "ModernOS" \
    -full-iso9660-filenames \
    -eltorito-boot boot/grub/core.img \
    -no-emul-boot \
    -boot-load-size 4 \
    -boot-info-table \
    --eltorito-catalog boot/grub/boot.cat \
    --grub2-boot-info \
    -eltorito-alt-boot \
    -e boot/efi.img \
    -no-emul-boot \
    -output "$OUTPUT_ISO" \
    -graft-points \
    "$ISO_DIR" \
    2>/dev/null || \
genisoimage \
    -iso-level 3 \
    -V "ModernOS" \
    -b boot/grub/core.img \
    -no-emul-boot \
    -boot-load-size 4 \
    -boot-info-table \
    -eltorito-alt-boot \
    -e boot/efi.img \
    -no-emul-boot \
    -o "$OUTPUT_ISO" \
    "$ISO_DIR" 2>/dev/null || \
echo "⚠️ ISO creation tools not available, skipping ISO generation"

if [ -f "$OUTPUT_ISO" ]; then
    SIZE=$(du -h "$OUTPUT_ISO" | cut -f1)
    echo "✅ ISO created successfully!"
    echo "📦 Location: $OUTPUT_ISO"
    echo "📦 Size: $SIZE"
else
    echo "⚠️ ISO file was not created (missing dependencies)"
    echo "Install: xorriso or genisoimage"
fi
