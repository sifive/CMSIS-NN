#!/bin/bash
#
# SPDX-FileCopyrightText: Copyright 2024 Arm Limited and/or its affiliates <open-source-office@arm.com>
#
# SPDX-License-Identifier: Apache-2.0
#
# Quick build script for CMSIS-NN
# Usage: ./cmake/build.sh [OPTIONS]
#

set -e

# Default values
TARGET_CPU="cortex-m55"
TARGET_RISCV_ARCH="rv64imafdc"
TOOLCHAIN="arm-none-eabi-gcc"
OPTIMIZATION="-Ofast"
BUILD_DIR="build"
CLEAN=false
VERBOSE=false

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Options:
    -c, --cpu CPU               Target CPU (default: cortex-m55)
                                Options: cortex-m0, cortex-m3, cortex-m4, cortex-m7,
                                         cortex-m33, cortex-m55, cortex-m85
    -t, --toolchain TOOLCHAIN   Toolchain to use (default: arm-none-eabi-gcc)
                                Options: arm-none-eabi-gcc, armclang, riscv64-clang
    -r, --riscv-arch ARCH       RISC-V architecture (default: rv64imafdc)
                                Options: rv64i, rv64im, rv64imf, rv64imafd,
                                         rv64imafdc, rv64imafdcv, rv64imafdcv_zfh
    -o, --optimization LEVEL    Optimization level (default: -Ofast)
                                Options: -O0, -O1, -O2, -O3, -Os, -Ofast
    -b, --build-dir DIR         Build directory (default: build)
    --clean                     Clean build directory before building
    -v, --verbose               Verbose output
    -h, --help                  Show this help message

Examples:
    # Build for Cortex-M55 with default settings
    $0

    # Build for Cortex-M7 with size optimization
    $0 --cpu cortex-m7 --optimization -Os

    # Build for RISC-V with RVV support
    $0 --toolchain riscv64-clang --riscv-arch rv64imafdcv

    # Build for RISC-V with NEON to RVV conversion
    $0 --toolchain riscv64-clang --riscv-arch rv64imafdc

    # Clean build for Cortex-M4
    $0 --cpu cortex-m4 --clean

    # Build with armclang
    $0 --toolchain armclang

EOF
    exit 0
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--cpu)
            TARGET_CPU="$2"
            shift 2
            ;;
        -t|--toolchain)
            TOOLCHAIN="$2"
            shift 2
            ;;
        -r|--riscv-arch)
            TARGET_RISCV_ARCH="$2"
            shift 2
            ;;
        -o|--optimization)
            OPTIMIZATION="$2"
            shift 2
            ;;
        -b|--build-dir)
            BUILD_DIR="$2"
            shift 2
            ;;
        --clean)
            CLEAN=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            usage
            ;;
    esac
done

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( dirname "$SCRIPT_DIR" )"

echo -e "${GREEN}=== CMSIS-NN Build Script ===${NC}"
echo "Project Root: $PROJECT_ROOT"
echo "Build Directory: $BUILD_DIR"
if [ "$TOOLCHAIN" = "riscv64-clang" ]; then
    echo "Toolchain: $TOOLCHAIN"
    echo "Target RISC-V Architecture: $TARGET_RISCV_ARCH"
    echo "NEON to RVV Conversion: Enabled (-msifive-recode=neon)"
else
    echo "Target CPU: $TARGET_CPU"
    echo "Toolchain: $TOOLCHAIN"
fi
echo "Optimization: $OPTIMIZATION"
echo ""

# Validate toolchain
if [ ! -f "$SCRIPT_DIR/${TOOLCHAIN}.cmake" ]; then
    echo -e "${RED}Error: Toolchain file not found: $SCRIPT_DIR/${TOOLCHAIN}.cmake${NC}"
    exit 1
fi

# Clean if requested
if [ "$CLEAN" = true ]; then
    echo -e "${YELLOW}Cleaning build directory...${NC}"
    rm -rf "$BUILD_DIR"
fi

# Create build directory
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Configure
echo -e "${YELLOW}Configuring CMake...${NC}"
if [ "$VERBOSE" = true ]; then
    if [ "$TOOLCHAIN" = "riscv64-clang" ]; then
        cmake .. \
            -DCMAKE_TOOLCHAIN_FILE="$SCRIPT_DIR/${TOOLCHAIN}.cmake" \
            -DTARGET_RISCV_ARCH="$TARGET_RISCV_ARCH" \
            -DCMSIS_OPTIMIZATION_LEVEL="$OPTIMIZATION" \
            -DCMAKE_VERBOSE_MAKEFILE=ON
    else
        cmake .. \
            -DCMAKE_TOOLCHAIN_FILE="$SCRIPT_DIR/${TOOLCHAIN}.cmake" \
            -DTARGET_CPU="$TARGET_CPU" \
            -DCMSIS_OPTIMIZATION_LEVEL="$OPTIMIZATION" \
            -DCMAKE_VERBOSE_MAKEFILE=ON
    fi
else
    if [ "$TOOLCHAIN" = "riscv64-clang" ]; then
        cmake .. \
            -DCMAKE_TOOLCHAIN_FILE="$SCRIPT_DIR/${TOOLCHAIN}.cmake" \
            -DTARGET_RISCV_ARCH="$TARGET_RISCV_ARCH" \
            -DCMSIS_OPTIMIZATION_LEVEL="$OPTIMIZATION"
    else
        cmake .. \
            -DCMAKE_TOOLCHAIN_FILE="$SCRIPT_DIR/${TOOLCHAIN}.cmake" \
            -DTARGET_CPU="$TARGET_CPU" \
            -DCMSIS_OPTIMIZATION_LEVEL="$OPTIMIZATION"
    fi
fi

# Build
echo -e "${YELLOW}Building...${NC}"
if [ "$VERBOSE" = true ]; then
    make VERBOSE=1
else
    make
fi

# Check if library was created
if [ -f "libcmsis-nn.a" ]; then
    SIZE=$(ls -lh libcmsis-nn.a | awk '{print $5}')
    echo -e "${GREEN}Build successful!${NC}"
    echo "Library: $BUILD_DIR/libcmsis-nn.a ($SIZE)"
else
    echo -e "${RED}Build failed: libcmsis-nn.a not found${NC}"
    exit 1
fi

echo -e "${GREEN}Done!${NC}"
