# ModernOS Build System Makefile

.PHONY: all clean iso kernel rootfs desktop test setup help install-deps

VERSION := 1.0.0
ARCH := x86_64
ISO_NAME := modernos-$(VERSION)-$(ARCH).iso

help:
	@echo "ModernOS Build System"
	@echo ""
	@echo "Usage:"
	@echo "  make setup      - Setup build environment"
	@echo "  make kernel     - Build Linux kernel"
	@echo "  make rootfs     - Build root filesystem"
	@echo "  make desktop    - Build desktop environment"
	@echo "  make iso        - Create bootable ISO"
	@echo "  make test       - Test ISO in QEMU"
	@echo "  make all        - Build everything"
	@echo "  make clean      - Clean build artifacts"
	@echo "  make install-deps - Install dependencies"

all: kernel rootfs desktop iso
	@echo "ISO location: build/iso/$(ISO_NAME)"

setup:
	@./scripts/setup-env.sh

kernel:
	@./scripts/build-kernel.sh

rootfs:
	@./scripts/build-rootfs.sh

desktop:
	@./scripts/build-desktop.sh

iso:
	@./scripts/create-iso.sh

test:
	@./scripts/test-iso.sh

clean:
	@rm -rf build/tmp build/logs build/iso-staging
	@rm -rf build/rootfs/*
	@rm -f build/iso/*.iso
	@rm -f build/test-disk.qcow2
	@rm -f build/OVMF_VARS.fd
	@echo "Clean completed"

install-deps:
	@echo "Installing build dependencies..."
	@if [ -f /etc/debian_version ]; then apt-get update && apt-get install -y debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin mtools dosfstools qemu-system-x86 qemu-utils build-essential bc bison flex libssl-dev libelf-dev libncurses5-dev pahole dwarves cpio unzip xz-utils zstd; elif [ -f /etc/arch-release ]; then pacman -Syu --noconfirm && pacman -S --noconfirm debootstrap squashfs-tools libisoburn grub mtools dosfstools qemu-full base-devel bc bison flex openssl elfutils ncurses pahole cpio unzip xz zstd; else echo "Unsupported distribution"; fi

.DEFAULT_GOAL := all
