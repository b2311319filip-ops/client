# 🚀 ModernOS v1.0

<div align="center">

![ModernOS Logo](https://img.shields.io/badge/ModernOS-v1.0.0-blue)
![License](https://img.shields.io/badge/License-GPL--3.0-green)
![Build Status](https://img.shields.io/badge/Build-Passing-brightgreen)
![Platform](https://img.shields.io/badge/Platform-x86__64-orange)

**A modern, lightweight, and beautiful Linux-based operating system**

</div>

---

## 📖 Table of Contents

- [Features](#-features)
- [Screenshots](#-screenshots)
- [System Requirements](#-system-requirements)
- [Quick Start](#-quick-start)
- [Installation](#-installation)
- [Building from Source](#-building-from-source)
- [Documentation](#-documentation)
- [Contributing](#-contributing)
- [License](#-license)

---

## ✨ Features

### 🎨 Modern Desktop Environment
- **Wayland Compositor** - Smooth, secure display server
- **Glassmorphism UI** - Beautiful transparent effects
- **Dark/Light Themes** - Auto-switching based on time
- **Customizable Panel** - Taskbar with system indicators
- **App Launcher** - Fast application search and launch

### 🔧 System Features
- **Linux Kernel 6.6** - Latest stable kernel
- **systemd Init** - Modern service management
- **Btrfs Support** - Advanced filesystem with snapshots
- **Secure Boot** - UEFI secure boot support
- **Full Disk Encryption** - LUKS2 encryption option

### 📦 Package Management
- **APT Backend** - Debian package compatibility
- **Flatpak Support** - Universal app packages
- **mos CLI** - Custom package manager
- **GUI Store** - Graphical software center

### 🔒 Security
- **AppArmor** - Mandatory access control
- **Firewall** - Built-in nftables firewall
- **Automatic Updates** - Security patches
- **Sandboxing** - Application isolation

---

## 🖼️ Screenshots

| Desktop | Settings | File Manager |
|---------|----------|--------------|
| ![Desktop](docs/screenshots/desktop.png) | ![Settings](docs/screenshots/settings.png) | ![Files](docs/screenshots/files.png) |

---

## 💻 System Requirements

### Minimum Requirements
- **CPU**: 64-bit dual-core processor (2 GHz)
- **RAM**: 4 GB
- **Storage**: 20 GB free space
- **Display**: 1280x720 resolution

### Recommended Requirements
- **CPU**: 64-bit quad-core processor (3+ GHz)
- **RAM**: 8 GB or more
- **Storage**: 50 GB SSD
- **Display**: 1920x1080 resolution or higher

### Hardware Support
- ✅ Intel HD Graphics
- ✅ AMD Radeon
- ⚠️ NVIDIA (nouveau driver, proprietary available)
- ✅ WiFi (most chipsets)
- ✅ Bluetooth 4.0+
- ✅ Touchpad gestures

---

## 🚀 Quick Start

### Download Pre-built ISO
```bash
# Download the latest release
wget https://github.com/modernos/modernos/releases/download/v1.0.0/modernos-1.0.0-x86_64.iso

# Verify checksum
sha256sum modernos-1.0.0-x86_64.iso

# Create bootable USB
sudo dd if=modernos-1.0.0-x86_64.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

### Test in QEMU
```bash
# Install QEMU
sudo apt install qemu-system-x86

# Run ModernOS
qemu-system-x86_64 \
    -m 4096 \
    -smp 4 \
    -cdrom modernos-1.0.0-x86_64.iso \
    -boot d \
    -enable-kvm
```

---

## 📥 Installation

1. **Boot from USB** - Insert bootable USB and restart computer
2. **Try or Install** - Choose "Try ModernOS" or "Install ModernOS"
3. **Follow Wizard** - Complete the installation wizard
4. **Restart** - Remove USB and enjoy ModernOS!

### Installation Options
- 🔄 **Dual Boot** - Install alongside existing OS
- 🗑️ **Erase Disk** - Clean installation
- 🔐 **Encryption** - Full disk encryption with LUKS2
- 📊 **Manual Partition** - Custom partition scheme

---

## 🔨 Building from Source

### Prerequisites
- Debian/Ubuntu or Arch Linux
- 50 GB free space
- 8 GB RAM minimum
- Root/sudo access

### Build Steps

```bash
# Clone repository
git clone https://github.com/modernos/modernos.git
cd modernos

# Setup build environment
sudo ./scripts/setup-env.sh

# Build everything
make all

# Or build individual components
make kernel      # Build kernel
make rootfs      # Build root filesystem
make desktop     # Build desktop environment
make iso         # Create ISO image

# Test in QEMU
make test

# Clean build artifacts
make clean
```

### Build Time Estimates
| Component | Time (typical) |
|-----------|----------------|
| Kernel | 30-60 minutes |
| RootFS | 15-30 minutes |
| Desktop | 10-20 minutes |
| ISO Creation | 5-10 minutes |
| **Total** | **60-120 minutes** |

---

## 📚 Documentation

- **[BUILD.md](docs/BUILD.md)** - Detailed build instructions
- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - System architecture overview
- **[CONTRIBUTING.md](docs/CONTRIBUTING.md)** - How to contribute
- **[INSTALL.md](docs/INSTALL.md)** - Installation guide
- **[USER_GUIDE.md](docs/USER_GUIDE.md)** - User manual

---

## 🤝 Contributing

We welcome contributions! Here's how you can help:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Commit** your changes (`git commit -m 'Add amazing feature'`)
4. **Push** to the branch (`git push origin feature/amazing-feature`)
5. **Open** a Pull Request

### Areas We Need Help
- 🎨 UI/UX design improvements
- 📝 Documentation
- 🐛 Bug fixes
- ✨ New features
- 🌍 Translations
- 🧪 Testing

---

## 📄 License

This project is licensed under the GPL-3.0 License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- Linux kernel community
- GNOME/GTK developers
- Wayland/wlroots contributors
- Debian/Ubuntu teams
- All open source contributors

---

<div align="center">

**Made with ❤️ by the ModernOS Team**

[Website](https://modernos.org) • [Twitter](https://twitter.com/modernos) • [Discord](https://discord.gg/modernos)

</div>
