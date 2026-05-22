#!/bin/bash
# ModernOS Clean Script
set -e

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "🧹 Cleaning ModernOS build artifacts..."

# Remove temporary build files
rm -rf "$BUILD_DIR/build/tmp"
rm -rf "$BUILD_DIR/build/logs"
rm -rf "$BUILD_DIR/build/iso-staging"

# Clean rootfs (keep structure)
rm -rf "$BUILD_DIR/build/rootfs"/*

# Remove ISO files
rm -f "$BUILD_DIR/build/iso"/*.iso

# Remove test disk images
rm -f "$BUILD_DIR/build/test-disk.qcow2"
rm -f "$BUILD_DIR/build/OVMF_VARS.fd"

# Remove environment file
rm -f "$BUILD_DIR/.env"

echo "✅ Clean completed!"
echo ""
echo "Directory structure preserved:"
ls -la "$BUILD_DIR/build/"
