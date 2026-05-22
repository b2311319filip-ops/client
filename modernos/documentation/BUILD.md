# ModernOS Build Instructions

## Prerequisites

### Hardware Requirements
- **CPU**: 64-bit quad-core processor (3+ GHz recommended)
- **RAM**: 8 GB minimum, 16 GB recommended
- **Storage**: 50 GB free space minimum
- **Network**: Broadband internet connection

### Supported Host Distributions
- Debian 12+ (Bookworm)
- Ubuntu 22.04+ (Jammy)
- Linux Mint 21+
- Arch Linux
- Manjaro
- EndeavourOS

## Quick Start

```bash
# Clone the repository
git clone https://github.com/modernos/modernos.git
cd modernos

# Setup build environment (requires root)
sudo ./scripts/setup-env.sh

# Build everything
make all

# The ISO will be at: build/iso/modernos-1.0.0-x86_64.iso
```

## Step-by-Step Build Process

### 1. Install Build Dependencies

#### Debian/Ubuntu
```bash
sudo apt update
sudo apt install -y \
    build-essential bc bison flex libssl-dev \
    libelf-dev libncurses5-dev pahole dwarves \
    cpio unzip xz-utils zstd lz4 pkg-config \
    debootstrap squashfs-tools xorriso mtools \
    dosfstools grub-pc-bin grub-efi-amd64-bin \
    qemu-system-x86 qemu-utils ovmf git wget curl
```

#### Arch Linux
```bash
sudo pacman -Syu
sudo pacman -S --noconfirm \
    base-devel bc bison flex openssl elfutils \
    ncurses pahole cpio unzip xz zstd lz4 \
    debootstrap squashfs-tools libisoburn mtools \
    dosfstools grub qemu-full ovmf git wget curl
```

### 2. Setup Build Environment

```bash
cd modernos
sudo ./scripts/setup-env.sh
```

This script will:
- Create necessary directories
- Set up environment variables
- Install additional dependencies
- Configure build tools

### 3. Build Components Individually

#### Build Kernel
```bash
make kernel
```
Time: 30-60 minutes depending on hardware

The kernel build will:
- Download Linux 6.6 source
- Apply ModernOS patches
- Configure with optimized settings
- Compile with all CPU cores
- Install to rootfs
- Create initramfs

#### Build Root Filesystem
```bash
make rootfs
```
Time: 15-30 minutes

RootFS build will:
- Create Debian base with debootstrap
- Install essential packages
- Configure systemd services
- Set up users and permissions
- Configure network and locale

#### Build Desktop Environment
```bash
make desktop
```
Time: 10-20 minutes

Desktop build will:
- Install Wayland compositor
- Set up GTK4/libadwaita
- Install GNOME components
- Configure themes and icons
- Set up display manager

#### Create ISO
```bash
make iso
```
Time: 5-10 minutes

ISO creation will:
- Create squashfs from rootfs
- Set up GRUB bootloader
- Configure UEFI boot
- Generate hybrid ISO

### 4. Test the ISO

```bash
# Test in QEMU
make test

# Or run manually
qemu-system-x86_64 \
    -m 4096 \
    -smp 4 \
    -cdrom build/iso/modernos-1.0.0-x86_64.iso \
    -boot d \
    -enable-kvm
```

## Build Configuration

### Environment Variables

Edit `.env` file to customize:

```bash
MODERNOS_VERSION="1.0.0"
MODERNOS_ARCH="x86_64"
MODERNOS_BUILD_TYPE="release"
MODERNOS_KERNEL_VERSION="6.6.0"
MAKEFLAGS="-j$(nproc)"
CFLAGS="-O2 -pipe -march=x86-64 -mtune=generic"
```

### Kernel Configuration

Edit `config/kernel/.config` for custom kernel options.

### Package Selection

Modify `scripts/build-rootfs.sh` to add/remove packages.

## Troubleshooting

### Common Issues

#### "debootstrap: command not found"
```bash
# Install debootstrap
sudo apt install debootstrap  # Debian/Ubuntu
sudo pacman -S debootstrap     # Arch
```

#### "xorriso: command not found"
```bash
sudo apt install xorriso
sudo pacman -S libisoburn
```

#### "GRUB installation failed"
```bash
# Ensure GRUB tools are installed
sudo apt install grub-pc-bin grub-efi-amd64-bin
sudo pacman -S grub
```

#### Build runs out of disk space
```bash
# Clean build artifacts
make clean

# Check available space
df -h

# Need at least 50GB free
```

#### Kernel compilation fails
```bash
# Install missing dependencies
sudo apt install libssl-dev libelf-dev libncurses5-dev
sudo pacman -S openssl elfutils ncurses

# Clean and retry
rm -rf build/tmp/linux-*
make kernel
```

### Build Logs

Check logs in `build/logs/`:
- `kernel-build.log` - Kernel compilation log
- `rootfs-build.log` - RootFS creation log
- `desktop-build.log` - Desktop build log

### Getting Help

1. Check existing issues on GitHub
2. Review build logs for errors
3. Join Discord community
4. Open a new issue with logs

## Advanced Topics

### Cross-compilation

Building for ARM64:
```bash
export MODERNOS_ARCH="arm64"
make ARCH=arm64 all
```

### Custom Kernel Patches

Add patches to `src/kernel/patches/` directory.
They will be applied automatically during kernel build.

### Custom Packages

Create package definitions in `packages/` directory.

### Optimization Flags

For performance tuning, edit CFLAGS in `.env`:
```bash
# Generic (default)
CFLAGS="-O2 -pipe -march=x86-64 -mtune=generic"

# Intel
CFLAGS="-O2 -pipe -march=native -mtune=native"

# AMD Ryzen
CFLAGS="-O2 -pipe -march=znver3 -mtune=znver3"
```

## Build Output

After successful build:
```
build/
├── iso/
│   └── modernos-1.0.0-x86_64.iso    # Final ISO image
├── rootfs/                           # Root filesystem
│   ├── boot/
│   │   ├── vmlinuz-modernos         # Kernel
│   │   └── initramfs-modernos.img   # Initramfs
│   ├── etc/
│   ├── usr/
│   └── ...
├── tmp/                              # Temporary files
└── logs/                             # Build logs
```

## Next Steps

1. Test ISO in QEMU (`make test`)
2. Write to USB drive
3. Boot on real hardware
4. Install to disk
5. Enjoy ModernOS!
