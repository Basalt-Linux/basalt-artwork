#!/bin/bash
# Build the basalt-artwork Debian package.
set -e

fix_background_permissions() {
    # Ensure packaged directories have standard permissions to avoid build warnings.
    if [ -d backgrounds ]; then
        find backgrounds -type d -exec chmod 755 {} +
    fi
}

case "$1" in
    --debian|"")
        echo "Building Debian package..."
        fix_background_permissions
        dpkg-buildpackage -us -uc -b

        echo "Creating debs directory and moving debian artifacts..."
        mkdir -p debs
        mv ../*.deb debs/ 2>/dev/null || true
        mv ../*.changes debs/ 2>/dev/null || true
        mv ../*.dsc debs/ 2>/dev/null || true
        mv ../*.tar.* debs/ 2>/dev/null || true
        mv ../*.buildinfo debs/ 2>/dev/null || true

        echo "Cleaning build artifacts..."
        rm -f debian/*.debhelper.log debian/*.substvars debian/files
        rm -rf debian/.debhelper/
        rm -f ../*.buildinfo 2>/dev/null || true

        echo "Debian package build completed!"
        echo "Debian artifacts moved to debs/ directory"
        ;;
    --clean)
        rm -rf debs
        rm -f debian/*.debhelper.log debian/*.substvars debian/files
        rm -rf debian/.debhelper/
        ;;
    -h|--help)
        echo "Usage: $0 [OPTIONS]"
        echo "Options:"
        echo "  --debian        Build Debian package (default)"
        echo "  --clean         Clean build artifacts"
        echo "  -h, --help      Show this help message"
        ;;
    *)
        echo "Unknown option: $1"
        exit 1
        ;;
esac
