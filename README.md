# AERA Recovery Project device tree for Realme 8 (`nashc`)

- **Device:** Realme 8 (`RMX3085` / `RMX3085L1`)
- **Codename:** `nashc`
- **Platform:** MediaTek Helio G95 (`mt6785`)
- **Kernel:** Linux 4.19 (non-GKI, `CONFIG_WLAN_DRV_BUILD_IN=y`, `CONFIG_TRUSTONIC_TEE_SUPPORT=y`, `CONFIG_EROFS_FS=y`, `CONFIG_FS_ENCRYPTION_INLINE_CRYPT=y`)
- **Display:** 1080×2400 OLED (top-left punch-hole cutout `M -540,0 L -540,115 L -390,115 L -390,0 Z`)
- **Partition layout:** Non-A/B, dynamic partitions (`main` group: `system`, `system_ext`, `vendor`, `product`, `odm`), dedicated **128 MiB** `recovery` partition, boot header v2
- **Encryption:** FBE v2 (`aes-256-xts:aes-256-cts:v2+inlinecrypt_optimized`) + metadata encryption (`ext4`) via **Trustonic TEE** (`mcDriverDaemon`, `keymaster@4.0-service.trustonic`, `libMcGatekeeper.so`)
- **Graphics:** ARM Mali Valhall r32p1 (`libGLES_mali.so`) + MediaTek `allocator@4.0` / `mapper@4.0` (exact `DT_NEEDED` closure including `vendor/lib64/mt6785/libdpframework.so` and `libpq_prot.so`)
- **Wi-Fi:** Built-in MTK WMT driver (`wmt_loader`, `wmt_launcher`, `soc1_0_*` + `WIFI_RAM_CODE_soc1_0_2a_1.bin` firmware, `/dev/wmtWifi`)

Generated from:
- `AdamNub/android_device_realme_nashc` (`rr-17.0`)
- `AdamNub/android_vendor_realme_nashc` (`rr-17.0`)
- `AdamNub/android_kernel_realme_nashc` (`nashc_defconfig`, `rr-17.0`)
- `pradeepdhibar/android_hardware_mediatek` (`lineage-23.2-nashc`)
- AERA Recovery Project references (`aera-16.0`: `android_bootable_recovery`, `android_vendor_recovery`, `infiniti`, `instantnoodlep`)

## Local Manifest (`.repo/local_manifests/nashc.xml`)

`create_pl_dev.recovery` and `android.hardware.health-service.mediatek-recovery` come from `hardware/mediatek`, which is not in the default AERA manifest:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
    <project path="device/realme/nashc"
             name="AdamNub/android_device_realme_nashc-AERA"
             remote="github"
             revision="aera-16.0" />
    <project path="hardware/mediatek"
             name="pradeepdhibar/android_hardware_mediatek"
             remote="github"
             revision="lineage-23.2-nashc" />
</manifest>
```

> Note: `hardware/mediatek/Android.bp` imports the `hardware/google/interfaces` and `hardware/google/pixel` Soong namespaces. If Soong warns or fails on missing imports in a minimal AERA sync, verify those directories exist or remove unused imports/subdirs not needed by `create_pl_dev` and `aidl/health`.

## What is included

- Full AERA build system files: `Android.bp`, `Android.mk`, `AndroidProducts.mk`, `BoardConfig.mk`, `device.mk`, `twrp_nashc.mk`, `aera_nashc.mk`, `vendorsetup.sh`, `system.prop`
- Non-A/B `recovery.fstab` (supporting both `erofs` and `ext4` dynamic partitions) and `twrp.flags`
- `init.recovery.mt6785.rc`: UFS preloader symlinks, read-only `/mnt/vendor/persist` mount (safe — **no `--sfs-reformat`**), `mobicore` (`mcDriverDaemon`), `prepdecrypt` ordering, `vendor.keymaster-4-0-trustonic`, `vendor.gatekeeper-1-0`, and `aera-gralloc`
- `init.recovery.usb.rc`: `usb0` (`11200000.xhci0`) configfs setup for `adb`, `sideload`, `mtp`, `mtp,adb`, and `fastbootd`
- `init.recovery.wifi.rc`: `wmt_loader` / `wmt_launcher` + `/dev/wmtWifi` STA trigger + `wpa_supplicant`
- `prepdecrypt.sh`: non-A/B dynamic partition OS/SPL reader (prevents placeholder `99.87.36` / `2099-12-31` props from reaching Keymaster)
- Matched proprietary blobs copied from `AdamNub/android_vendor_realme_nashc`:
  - Trustonic TEE + Keymaster 4.0 + Gatekeeper + full `vendor/app/mcRegistry/` + referenced `odm/vendor/app/mcRegistry/` `.drbin`/`.tlbin`
  - Mali Valhall r32p1 + MediaTek Allocator/Mapper 4.0 with full ELF `DT_NEEDED` closure (including `mt6785/libdpframework.so` and `mt6785/libpq_prot.so`)
  - WMT loader/launcher + Wi-Fi/MCU/BT firmware files

## Build Instructions

```bash
# Clone AERA Recovery source (aera-16.0)
mkdir -p ~/AERA_16.0 && cd ~/AERA_16.0
repo init -u https://github.com/AERA-Recovery/android_manifest -b aera-16.0
# Add .repo/local_manifests/nashc.xml above, then sync:
repo sync -c -j$(nproc)

# Place prebuilt Image.gz (+ dtb.img / dtbo.img) in device/realme/nashc/prebuilt/
# (AERA's minimal manifest does not ship Lineage inline kernel build tasks.)

# Build
export AERA_BUILD_DEVICE=nashc
source build/envsetup.sh
lunch twrp_nashc-bp2a-eng
m -j$(nproc) adbd recoveryimage
```

Output will be written to `out/target/product/nashc/recovery.img`.

## Important Bring-Up Notes (Verify on Hardware)

This tree is **untested on hardware** — verify these items after first boot using `adb pull /tmp/recovery.log`, `adb logcat -d -b all`, and `adb shell dmesg`:

1. **Kernel & boot**: Place prebuilt `Image.gz` + `dtb.img` + `dtbo.img` in `prebuilt/` (Linux 4.19 non-GKI). Note that `AERA_ENABLE_ROOT_MANAGER=0` because AERA's bundled KernelSU/Next/SukiSU modules target GKI kernels only; continue using your `KernelSU-Next-Builder-` non-GKI kernel workflow if you want root.
2. **Backlight range**: `AERA_DEFAULT_BRIGHTNESS := 1000` matches `init.mt6785.power.rc`, and `AERA_MAX_BRIGHTNESS := 2047` is set as a safe starting value — confirm via `cat /sys/class/leds/lcd-backlight/max_brightness`.
3. **Decryption**: Confirm `prepdecrypt` logs the real ROM `ro.build.version.release` / `ro.build.version.security_patch` / `ro.vendor.build.security_patch` before `vendor.keymaster-4-0-trustonic` starts. If `mcDriverDaemon` logs `EROFS` on `/mnt/vendor/persist`, revisit the `ro` mount option only after backing up `persist`.
4. **Mali GPU rendering & `libion`**: Check `recovery.log` for zero-copy native-buffer GPU initialization and verify `libGLES_mali.so` + `aera-gralloc` start cleanly with AERA's AOSP `libion.so` / `libdmabufheap.so` / `libdpframework.so`.
5. **Wi-Fi**: Confirm `wmt_loader`, `wmt_launcher`, `/dev/wmtWifi`, and `wlan0` come up post-decrypt and that MAC address stays stable across boots.
6. **Vibrator (optional)**: `pradeepdhibar/android_hardware_mediatek` ships `android.hardware.vibrator-service.mediatek` as `vendor: true` (not `recovery_available: true`), so haptics are left unconfigured until adapted for recovery.
7. **CPU temperature node**: `AERA_CUSTOM_CPU_TEMP_PATH` is commented out; check which `/sys/class/thermal/thermal_zoneX/type` reads `mtktscpu` and uncomment it.
8. **Linux 4.19 bionic patch**: If you encounter subprocess/network issues tied to `POSIX_SPAWN_CLOEXEC_DEFAULT` on 4.19 (like in your ROM tree), apply `AdamNub/bionic-patches-for-nashc` in the AERA `bionic/` repo.
9. **Safety**: Always keep a known-good stock/TWRP `recovery.img` and back up important data before testing decryption or flashing.
