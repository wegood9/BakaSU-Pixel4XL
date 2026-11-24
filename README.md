# BakaSU + SuSFS Kernel for Google Pixel 4 XL (coral / floral)

[![Kernel Version](https://img.shields.io/badge/Kernel-4.14.276-blue.svg)](https://android.googlesource.com/kernel/msm/+/refs/heads/android-msm-coral-4.14-android13)
[![Target OS](https://img.shields.io/badge/Android-13%20Stock%20(TP1A.221005.002.B2)-green.svg)](https://developers.google.com/android/images#coral)
[![Root](https://img.shields.io/badge/Root-BakaSU%20(ReSukiSU%20v4.2.0--rc3)-orange.svg)](https://github.com/ReSukiSU/ReSukiSU)
[![Hiding](https://img.shields.io/badge/SuSFS-v2.3.0-red.svg)](https://gitlab.com/simonpunk/susfs4ksu)

A custom, high-performance Linux kernel for the **Google Pixel 4 XL** (`coral` / `floral`, Snapdragon 855 `SM8150`) built on official Google Stock Android 13 (`TP1A.221005.002.B2`), featuring **BakaSU** (ReSukiSU) root and **SuSFS v2.3.0** kernel-level stealth hiding.

Unlike generic custom kernels that suffer from broken touchscreens, failing Wi-Fi, or bootloops on stock Android 13, this kernel is built strictly against Google's official stock kernel source tree with native driver integration and standalone fastboot-flashable `boot.img` packaging.

---

## Features & Highlights

- **BakaSU / ReSukiSU v35171 (v4.2.0-rc3)**: Next-generation KernelSU implementation providing seamless superuser privileges without tampering with `/system` or `/vendor`. Fully compatible with ReSukiSU Manager and MKSU.
- **SuSFS v2.3.0 Integration**: Complete kernel-level anti-detection framework supporting:
  - Mount namespace hiding (`susfs_hide_sus_mnts`)
  - Kernel inline hooking for zero traces in userspace
  - AVC log spoofing and path isolation
  - Open redirect & Kstat spoofing
- **Built-in Google Touchscreen Driver (`fts_touch`)**: Google's official STMicroelectronics `ftm5` SPI touchscreen driver is integrated directly into the kernel image (`CONFIG_TOUCHSCREEN_FTS=y`), ensuring 100% responsive touch on boot without relying on proprietary out-of-tree vendor modules.
- **Built-in Qualcomm WLAN (`qcacld-3.0`) with `late_initcall`**: Full Qualcomm Wi-Fi driver source (`qcacld-3.0`, `qca-wifi-host-cmn`, and `fw-api`) is natively compiled into the kernel. The driver auto-initializes via `late_initcall`, creating `/dev/wlan` and `wlan0` seamlessly at boot. Wi-Fi connects instantly at full 802.11ac 5GHz speeds (500+ Mbps).
- **Vendor Module Loader Compatibility**: CFI stubs (`__cfi_slowpath`, `__cfi_slowpath_diag`) and modversion CRC compatibility patches in `kernel/module.c` ensure all existing stock vendor DLKM modules continue to load cleanly.
- **Standalone `boot.img` Delivery**: Direct fastboot flashable image (`boot.img`). No AnyKernel3 or custom recovery required.

---

## Device Compatibility

| Parameter | Specification |
| :--- | :--- |
| **Device Model** | Google Pixel 4 XL (`coral` / `floral`) |
| **SoC / Chipset** | Qualcomm Snapdragon 855 (`SM8150`) |
| **Target Firmware** | Google Official Factory Image: **Android 13** (`TP1A.221005.002.B2`, Oct 2022) |
| **Base Kernel** | `android-msm-coral-4.14-android13` (commit `6ef255005cea`, Linux 4.14.276) |

---

## Quick Installation (Flashing)

### 1. Prerequisites
- An unlocked bootloader on your Google Pixel 4 XL.
- Android platform tools (`fastboot` and `adb`) installed on your PC.
- Official Stock Android 13 (`TP1A.221005.002.B2`) installed on the phone.

### 2. Flash via Fastboot
1. Reboot the device into **Fastboot Mode**:
   ```bash
   adb reboot bootloader
   ```
   *(Or power off the phone, then hold **Volume Down + Power**).*

2. Verify your device is detected:
   ```bash
   fastboot devices
   ```

3. Flash the standalone boot image to the `boot` partition:
   ```bash
   fastboot flash boot pixel4xl_tp1a.221005.002.b2_bakasu_susfs_boot.img
   ```

4. Reboot into Android:
   ```bash
   fastboot reboot
   ```

### 3. Install Root Manager App
Download and install the **ReSukiSU Manager** APK (`com.resukisu.resukisu` v4.2.0-rc3 or newer) to manage superuser permissions and SuSFS modules.

---

## Building from Source

### 1. Prerequisites & Toolchains
The kernel must be compiled with Google's official Android Clang 12 (`clang-r416183b`) and GNU GCC 4.9 cross-compilers.

Download the required toolchains:
```bash
# Clang 12.0.5 (r416183b)
wget https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/heads/android13-release/clang-r416183b.tar.gz
mkdir -p /data/toolchains/clang-r416183b && tar -xf clang-r416183b.tar.gz -C /data/toolchains/clang-r416183b

# GCC 64-bit (aarch64-linux-android-4.9)
wget https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/aarch64/aarch64-linux-android-4.9/+archive/refs/heads/android13-release.tar.gz
mkdir -p /data/toolchains/gcc-arm64 && tar -xf android13-release.tar.gz -C /data/toolchains/gcc-arm64

# GCC 32-bit (arm-linux-androideabi-4.9)
wget https://android.googlesource.com/platform/prebuilts/gcc/linux-x86/arm/arm-linux-androideabi-4.9/+archive/refs/heads/android13-release.tar.gz
mkdir -p /data/toolchains/gcc-arm && tar -xf android13-release.tar.gz -C /data/toolchains/gcc-arm
```

### 2. Clone the Repository
Clone the repository recursively to fetch the BakaSU submodule:
```bash
git clone --recursive https://github.com/wegood9/BakaSU-Pixel4XL.git
cd BakaSU-Pixel4XL
```

### 3. Build Kernel Image
Run the included build script:
```bash
# Ensure toolchain paths match your system or export environment variables:
export CLANG_DIR="/data/toolchains/clang-r416183b"
export GCC64_DIR="/data/toolchains/gcc-arm64"
export GCC32_DIR="/data/toolchains/gcc-arm"

# Execute build
./build_kernel.sh
```
The compiled kernel will be generated at:
`out/arch/arm64/boot/Image.lz4`

### 4. Repack Standalone `boot.img`
Using `magiskboot` and the stock `boot.img` from factory image `TP1A.221005.002.B2`:
```bash
mkdir repack && cd repack
magiskboot unpack /path/to/stock/boot.img
cp ../out/arch/arm64/boot/Image.lz4 kernel
magiskboot repack /path/to/stock/boot.img ../out/pixel4xl_tp1a.221005.002.b2_bakasu_susfs_boot.img
```

---

## Technical Architecture & Root Cause Solutions

### 1. Official Stock 4.14.276 Base
This kernel is built strictly on Google's official stock `android-msm-coral-4.14-android13` release branch (`6ef255005cea`, Linux 4.14.276) for Android 13 `TP1A.221005.002.B2`. By targeting the official factory firmware base, it guarantees 100% binary stability and compatibility with Google's proprietary vendor HALs and blobs.

### 2. Solving Touchscreen Failure on Non-CFI Kernels
Pixel 4 XL utilizes an STMicroelectronics FTM5 controller communicating over SPI (`qupv3_se4_spi`). In stock Android, this is loaded as an out-of-tree vendor module (`ftm5.ko`) compiled with Clang CFI. In custom kernels without full kernel LTO/CFI, prebuilt `ftm5.ko` fails to link. Generic I2C ST touchscreen drivers do not bind to the SPI bus.
- **Solution**: Google's official SPI driver was ported directly into `drivers/input/touchscreen/ftm5` as built-in (`CONFIG_TOUCHSCREEN_FTS=y`), and stub CFI symbols (`__cfi_slowpath`, `__cfi_slowpath_diag`) were exported in `kernel/module.c`.

### 3. Solving Wi-Fi Failure & Driver Auto-load
Qualcomm's `qcacld-3.0` WLAN driver communicates with Android's Wi-Fi HAL via `/dev/wlan`. When compiling `qcacld-3.0` as built-in into the kernel (`#ifndef MODULE`), Qualcomm's driver intentionally defaulted to creating a sysfs node `/sys/kernel/boot_wlan/boot_wlan` and deferred calling `hdd_driver_load()` until userspace wrote to this sysfs node.
- **Solution**: In `drivers/staging/qcacld-3.0/core/hdd/src/wlan_hdd_main.c`, driver loading was hooked into Linux **`late_initcall`** (`late_initcall(hdd_module_init)`). On boot, `hdd_driver_load()` executes automatically after `icnss` and system buses are ready, creating `/dev/wlan` before Android userspace starts.

---

## Repository Structure

```
.
├── arch/arm64/configs/floral_defconfig  # Kernel configuration (BakaSU, SuSFS, FTS touch, WLAN)
├── build_kernel.sh                      # Automated build & repack script
├── drivers/
│   ├── input/touchscreen/ftm5/          # Google FTS SPI touchscreen driver
│   ├── kernelsu/                        # Symlink to KernelSU source
│   └── staging/
│       ├── fw-api/                      # Qualcomm WLAN firmware API headers
│       ├── qca-wifi-host-cmn/           # Qualcomm WLAN common host library
│       └── qcacld-3.0/                  # Qualcomm WLAN client driver (qcacld-3.0)
├── fs/
│   ├── susfs.c                          # SuSFS kernel implementation
│   └── ...                              # VFS hooks for SuSFS
├── include/linux/susfs.h                # SuSFS headers
├── kernel/module.c                      # Module loader with CRC & CFI compatibility
└── KernelSU/                            # ReSukiSU / BakaSU git submodule
```

---

## License & Credits

- **Linux Kernel**: Distributed under the terms of the [GNU General Public License v2 (GPL-2.0)](LICENSE).
- **Google Android MSM Kernel**: [android.googlesource.com](https://android.googlesource.com/kernel/msm.git)
- **0xSoul24/kernel_google_msm-4.14**: [github.com/0xSoul24/kernel_google_msm-4.14](https://github.com/0xSoul24/kernel_google_msm-4.14)
- **msnx/KernelSU-Pixel4XL**: [github.com/msnx/KernelSU-Pixel4XL](https://github.com/msnx/KernelSU-Pixel4XL)
- **ReSukiSU / BakaSU**: [github.com/ReSukiSU/ReSukiSU](https://github.com/ReSukiSU/ReSukiSU)
- **SuSFS**: [gitlab.com/simonpunk/susfs4ksu](https://gitlab.com/simonpunk/susfs4ksu)
- **Qualcomm Technologies & STMicroelectronics**: Hardware driver sources.
