#!/usr/bin/env bash

# Build Valdi binaries from source
# This script is useful when Git LFS files cannot be downloaded due to bandwidth limits

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null && pwd )"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "================================================================================================"
echo "Building Valdi Binaries from Source"
echo "================================================================================================"
echo ""
echo "This script will build the Valdi compiler and other necessary binaries from source."
echo "This is useful when Git LFS files cannot be downloaded due to bandwidth limits."
echo ""

# Detect platform
CURRENT_SYSTEM=$(uname)
if [[ "$CURRENT_SYSTEM" == "Linux" ]]; then
    PLATFORM="linux"
    echo "Detected platform: Linux"
elif [[ "$CURRENT_SYSTEM" == "Darwin" ]]; then
    PLATFORM="macos"
    echo "Detected platform: macOS"
else
    echo "Error: Unsupported platform: $CURRENT_SYSTEM"
    exit 1
fi

echo ""
echo "================================================================================================"
echo "Step 1: Building Valdi Compiler"
echo "================================================================================================"
echo ""

cd "$PROJECT_ROOT"

# Check if bazel is available
if ! command -v bazel &> /dev/null; then
    echo "Error: Bazel is not installed or not in PATH"
    echo "Please install Bazel first:"
    if [[ "$PLATFORM" == "macos" ]]; then
        echo "  brew install bazelisk"
    else
        echo "  Follow instructions at: https://bazel.build/install"
    fi
    exit 1
fi

# Build the compiler
echo "Building compiler with Bazel..."
bazel build //compiler/compiler:valdi-compiler

# Determine output path based on platform
if [[ "$PLATFORM" == "macos" ]]; then
    BIN_DIR="$PROJECT_ROOT/bin/compiler/macos"
else
    BIN_DIR="$PROJECT_ROOT/bin/compiler/linux"
fi

# Create bin directory if it doesn't exist
mkdir -p "$BIN_DIR"

# Copy the built compiler
BAZEL_BIN_PATH=$(bazel info bazel-bin)
COMPILER_SOURCE="$BAZEL_BIN_PATH/compiler/compiler/valdi-compiler"

if [[ ! -f "$COMPILER_SOURCE" ]]; then
    echo "Error: Compiler binary not found at $COMPILER_SOURCE"
    echo "Build may have failed. Check the output above for errors."
    exit 1
fi

echo "Copying compiler to $BIN_DIR/valdi_compiler..."
cp "$COMPILER_SOURCE" "$BIN_DIR/valdi_compiler"
chmod +x "$BIN_DIR/valdi_compiler"

# Verify the binary
BINARY_SIZE=$(stat -f%z "$BIN_DIR/valdi_compiler" 2>/dev/null || stat -c%s "$BIN_DIR/valdi_compiler" 2>/dev/null)
echo ""
echo "✓ Compiler built successfully!"
echo "  Location: $BIN_DIR/valdi_compiler"
echo "  Size: $(numfmt --to=iec-i --suffix=B $BINARY_SIZE 2>/dev/null || echo "$BINARY_SIZE bytes")"

# Check if it's an LFS pointer file (should be much larger than 1KB)
if [[ $BINARY_SIZE -lt 1000 ]]; then
    echo ""
    echo "⚠ Warning: Binary size is suspiciously small ($BINARY_SIZE bytes)"
    echo "  This might indicate the build didn't complete properly."
    echo "  Expected size: ~64MB"
    exit 1
fi

echo ""
echo "================================================================================================"
echo "Build Complete!"
echo "================================================================================================"
echo ""
echo "The Valdi compiler has been built and installed to:"
echo "  $BIN_DIR/valdi_compiler"
echo ""
echo "You can now proceed with the normal Valdi setup:"
echo "  cd npm_modules/cli"
echo "  npm run cli:install"
echo "  valdi dev_setup"
echo ""
echo "For more information, see: docs/INSTALL.md"
echo "================================================================================================"
