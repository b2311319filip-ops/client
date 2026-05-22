#!/bin/bash
# ModernOS Build Environment Setup Script
set -e

echo "🔧 Setting up ModernOS build environment..."

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [ "$EUID" -ne 0 ]; then
    log_warn "This script should be run as root"
    exit 1
fi

if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO=$ID
else
    log_error "Cannot detect Linux distribution"
    exit 1
fi

log_info "Detected distribution: $DISTRO"

install_dependencies_debian() {
    log_info "Installing dependencies for Debian/Ubuntu..."
    apt-get update
    apt-get install -y build-essential bc bison flex libssl-dev libelf-dev \
        libncurses5-dev pahole dwarves cpio unzip xz-utils zstd lz4 pkg-config \
        debootstrap squashfs-tools xorriso mtools dosfstools grub-pc-bin \
        grub-efi-amd64-bin efibootmgr qemu-system-x86 qemu-utils ovmf git \
        wget curl rsync python3 python3-pip cmake ninja-build libwayland-dev \
        wayland-protocols libxkbcommon-dev libpixman-1-dev libdrm-dev libgbm-dev \
        libegl-dev libgles2-mesa-dev libvulkan-dev libinput-dev libudev-dev \
        libdbus-1-dev libglib2.0-dev libgtk-4-dev libadwaita-1-dev librsvg2-dev \
        libxml2-dev libjson-glib-dev libpolkit-gobject-1-dev libnm-dev \
        libbluetooth-dev libpulse-dev libasound2-dev libpipewire-0.3-dev \
        libarchive-dev libsqlite3-dev libcurl4-openssl-dev libpng-dev libjpeg-dev \
        libfreetype6-dev fontconfig libfontconfig1-dev libharfbuzz-dev \
        libpango1.0-dev libcairo2-dev network-manager wireless-tools wpasupplicant \
        bluez cups avahi-daemon nfs-common fuse3 ntfs-3g exfatprogs btrfs-progs \
        xfsprogs cryptsetup lvm2 pciutils usbutils lm-sensors sysstat iotop \
        iproute2 iputils-ping net-tools openssh-client openssh-server locales \
        tzdata ca-certificates gnupg htop tree vim nano less bash-completion \
        apparmor apparmor-utils nftables iptables mesa-utils mesa-vulkan-drivers \
        vulkan-tools pipewire pipewire-pulse wireplumber alsa-utils firefox-esr \
        thunar alacritty gstreamer1.0-plugins-good gstreamer1.0-plugins-bad \
        gstreamer1.0-libav
    log_info "Debian/Ubuntu dependencies installed successfully"
}

install_dependencies_arch() {
    log_info "Installing dependencies for Arch Linux..."
    pacman -Syu --noconfirm
    pacman -S --noconfirm base-devel bc bison flex openssl elfutils ncurses \
        pahole cpio unzip xz zstd lz4 pkgconf debootstrap squashfs-tools \
        libisoburn mtools dosfstools grub efibootmgr qemu-full ovmf git wget \
        curl rsync python python-pip cmake ninja wayland wayland-protocols \
        libxkbcommon pixman libdrm libglvnd vulkan-headers vulkan-tools \
        libinput systemd dbus glib2 gtk4 libadwaita librsvg libxml2 json-glib \
        polkit networkmanager bluez bluez-utils pipewire wireplumber alsa-utils \
        canberra libarchive sqlite curl libpng libjpeg-turbo freetype2 \
        fontconfig harfbuzz pango cairo gstreamer gst-plugins-base \
        gst-plugins-good gst-plugins-bad gst-libav firefox thunar alacritty \
        htop tree vim nano less bash-completion glibc tzdata ca-certificates \
        gnupg wpa_supplicant cups avahi nfs-utils fuse3 ntfs-3g exfatprogs \
        btrfs-progs xfsprogs cryptsetup lvm2 pciutils usbutils lm_sensors \
        sysstat iotop iproute2 iputils net-tools openssh apparmor audit \
        nftables iptables mesa-utils vulkan-radeon vulkan-intel clang llvm \
        gdb strace perf linux linux-headers linux-firmware
    log_info "Arch Linux dependencies installed successfully"
}

create_directories() {
    log_info "Creating project directories..."
    mkdir -p build/{iso,rootfs,tmp,logs}
    mkdir -p config/{kernel,bootloader,system,network}
    mkdir -p src/{kernel/{patches,modules},desktop/{shell,panel,launcher,settings,filemanager,terminal,notifications,themes},system/{installer,updater,packagemanager,firstboot},apps/{browser,texteditor,imageviewer,mediaplayer}}
    mkdir -p rootfs/{etc/systemd/system,etc/sysctl.d,etc/modernos,usr/bin,var/log,home/user/{Desktop,Documents,Downloads,Pictures,Music,Videos},opt}
    mkdir -p scripts packages/{core,desktop,apps} documentation tests/{unit,integration,e2e} .github/workflows
    log_info "Project directories created successfully"
}

setup_environment() {
    log_info "Setting up build environment variables..."
    cat > .env << 'EOF'
MODERNOS_VERSION="1.0.0"
MODERNOS_ARCH="x86_64"
MODERNOS_BUILD_TYPE="release"
MODERNOS_KERNEL_VERSION="6.6.0"
MAKEFLAGS="-j$(nproc)"
CFLAGS="-O2 -pipe -march=x86-64 -mtune=generic"
EOF
    log_info "Build environment variables configured"
}

main() {
    log_info "Starting ModernOS build environment setup..."
    create_directories
    setup_environment
    
    case $DISTRO in
        ubuntu|debian|linuxmint|pop) install_dependencies_debian ;;
        arch|manjaro|endeavouros) install_dependencies_arch ;;
        *) log_warn "Unsupported distribution: $DISTRO" ;;
    esac
    
    log_info "✅ Build environment setup completed!"
    log_info "You can now start building ModernOS with: make all"
}

main "$@"
