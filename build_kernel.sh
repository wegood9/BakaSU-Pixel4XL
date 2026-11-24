#!/usr/bin/env bash
# ==============================================================================
# BakaSU (ReSukiSU) + SuSFS Kernel Build Script for Google Pixel 4 XL (coral)
# Target Android: Stock Android 13 (TP1A.221005.002.B2, Oct 2022)
# ==============================================================================

set -e

# Configuration
ARCH=arm64
SUBARCH=arm64
DEFCONFIG=floral_defconfig
OUT_DIR=out
JOBS=$(nproc --all 2>/dev/null || echo 4)

# Default toolchain paths (can be overridden by environment variables)
CLANG_DIR=${CLANG_DIR:-"/data/toolchains/clang-r416183b"}
GCC64_DIR=${GCC64_DIR:-"/data/toolchains/gcc-arm64"}
GCC32_DIR=${GCC32_DIR:-"/data/toolchains/gcc-arm"}

export PATH="${CLANG_DIR}/bin:${GCC64_DIR}/bin:${GCC32_DIR}/bin:${PATH}"

export ARCH=arm64
export SUBARCH=arm64
export CC=clang
export LD=ld.lld
export CLANG_TRIPLE=aarch64-linux-gnu-
export CROSS_COMPILE=aarch64-linux-android-
export CROSS_COMPILE_ARM32=arm-linux-androideabi-

echo "=========================================================="
echo " Building BakaSU + SuSFS Kernel for Pixel 4 XL (coral)"
echo " Compiler: $(clang --version | head -n 1)"
echo " Output Dir: ${OUT_DIR}"
echo " Jobs: ${JOBS}"
echo "=========================================================="

mkdir -p "${OUT_DIR}"

# Generate configuration if not present
if [ ! -f "${OUT_DIR}/.config" ]; then
    echo "[*] Generating defconfig: ${DEFCONFIG}..."
    make O="${OUT_DIR}" "${DEFCONFIG}"
fi

# Build Image.lz4
echo "[*] Compiling Image.lz4..."
make -j"${JOBS}" O="${OUT_DIR}" Image.lz4

echo "=========================================================="
echo " Build Completed Successfully!"
echo " Kernel Image: ${OUT_DIR}/arch/arm64/boot/Image.lz4"
echo "=========================================================="

# Optional repacking if stock boot.img is provided
STOCK_BOOT=${STOCK_BOOT:-"/data/workspace/stock_boot/boot.img"}
MAGISKBOOT=${MAGISKBOOT:-"/data/toolchains/magiskboot"}

if [ -f "${STOCK_BOOT}" ] && command -v "${MAGISKBOOT}" >/dev/null 2>&1; then
    echo "[*] Repacking boot.img..."
    REPACK_DIR=$(mktemp -d)
    cd "${REPACK_DIR}"
    "${MAGISKBOOT}" unpack "${STOCK_BOOT}"
    cp "${OLDPWD}/${OUT_DIR}/arch/arm64/boot/Image.lz4" kernel
    "${MAGISKBOOT}" repack "${STOCK_BOOT}" "${OLDPWD}/${OUT_DIR}/boot.img"
    cd "${OLDPWD}"
    rm -rf "${REPACK_DIR}"
    echo "[*] Standalone boot.img ready at: ${OUT_DIR}/boot.img"
fi
