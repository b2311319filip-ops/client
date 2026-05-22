#!/bin/bash
# ModernOS ISO Test Script (QEMU)
set -e

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ISO="$1"
RAM=${2:-4096}
CORES=${3:-4}

if [ -z "$ISO" ]; then
    # Find latest ISO
    ISO=$(ls -t "$BUILD_DIR/build/iso"/*.iso 2>/dev/null | head -1)
fi

if [ -z "$ISO" ] || [ ! -f "$ISO" ]; then
    echo "❌ No ISO file found!"
    echo "Usage: $0 <iso_file> [ram_mb] [cores]"
    exit 1
fi

echo "🔍 Testing ModernOS ISO in QEMU..."
echo "📀 ISO: $ISO"
echo "💾 RAM: ${RAM}MB"
echo "🖥️  Cores: $CORES"

# Create test disk if not exists
TEST_DISK="$BUILD_DIR/build/test-disk.qcow2"
if [ ! -f "$TEST_DISK" ]; then
    echo "💾 Creating test disk..."
    qemu-img create -f qcow2 "$TEST_DISK" 20G
fi

# Check for KVM support
KVM_OPTS=""
if [ -e /dev/kvm ]; then
    KVM_OPTS="-enable-kvm -cpu host"
fi

# Check for OVMF
OVMF_CODE="/usr/share/OVMF/OVMF_CODE.fd"
OVMF_VARS="$BUILD_DIR/build/OVMF_VARS.fd"

if [ ! -f "$OVMF_VARS" ]; then
    if [ -f "/usr/share/OVMF/OVMF_VARS.fd" ]; then
        cp "/usr/share/OVMF/OVMF_VARS.fd" "$OVMF_VARS"
    else
        echo "⚠️ OVMF_VARS not found, UEFI boot may not work"
    fi
fi

echo "🚀 Starting QEMU..."

qemu-system-x86_64 \
    -name "ModernOS Test" \
    -m $RAM \
    -smp $CORES \
    $KVM_OPTS \
    -machine q35 \
    -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" 2>/dev/null || true \
    -drive if=pflash,format=raw,file="$OVMF_VARS" 2>/dev/null || true \
    -cdrom "$ISO" \
    -boot order=d \
    -vga virtio \
    -display sdl,gl=on 2>/dev/null || -display gtk,gl=on 2>/dev/null || -display sdl 2>/dev/null || echo "⚠️ Display not available" \
    -audiodev pa,id=snd0 2>/dev/null || true \
    -device ich9-intel-hda 2>/dev/null || true \
    -device hda-output,audiodev=snd0 2>/dev/null || true \
    -netdev user,id=net0 \
    -device virtio-net-pci,netdev=net0 \
    -drive file="$TEST_DISK",if=virtio,format=qcow2 \
    -usb \
    -device usb-tablet \
    -serial stdio

echo "✅ QEMU test session ended"
