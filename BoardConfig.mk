#
# Copyright (C) 2026 The LineageOS Project
# Copyright (C) 2026 AERA Recovery Project contributors
# SPDX-License-Identifier: Apache-2.0
#
# AERA Recovery BoardConfig for Realme 8 (RMX3085 / RMX3085L1 / nashc)
# Platform: MediaTek Helio G95 (mt6785) | Kernel: Linux 4.19 (non-GKI)
#

DEVICE_PATH := device/realme/nashc

# Minimal recovery manifest support
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true
BUILD_BROKEN_PLUGIN_VALIDATION := soong-libaosprecovery_defaults soong-libguitwrp_defaults soong-libminuitwrp_defaults soong-vold_defaults

# A/B (nashc is non-A/B with dynamic partitions and dedicated recovery)
AB_OTA_UPDATER := false

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a-dotprod
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a55

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a55

# Assert
TARGET_OTA_ASSERT_DEVICE := RMX3085L1,RMX3085,nashc

# Bootloader / Platform
TARGET_BOOTLOADER_BOARD_NAME := RM6785
TARGET_NO_BOOTLOADER := true
TARGET_BOARD_PLATFORM := mt6785
TARGET_BOARD_PLATFORM_GPU := mali-valhall-r32p1
BOARD_HAS_MTK_HARDWARE := true

# Kernel & Boot Image (header v2, MediaTek offsets from device_realme_nashc)
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_KERNEL_BASE := 0x40078000
BOARD_KERNEL_OFFSET := 0x00008000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_KERNEL_TAGS_OFFSET := 0x0bc08000
BOARD_RAMDISK_OFFSET := 0x07c08000
BOARD_DTB_OFFSET := 0x0bc08000

BOARD_BOOT_HEADER_VERSION := 2
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true

# Use prebuilt kernel/DTB/DTBO if placed in prebuilt/ (recommended for AERA's
# minimal manifest, which does not ship Lineage inline kernel build tasks).
ifneq ($(wildcard $(DEVICE_PATH)/prebuilt/Image.gz),)
TARGET_NO_KERNEL := false
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz
AERA_FORCE_PREBUILT_KERNEL := 1
ifneq ($(wildcard $(DEVICE_PATH)/prebuilt/dtb.img),)
TARGET_PREBUILT_DTB := $(DEVICE_PATH)/prebuilt/dtb.img
BOARD_MKBOOTIMG_ARGS += --dtb $(TARGET_PREBUILT_DTB)
endif
ifneq ($(wildcard $(DEVICE_PATH)/prebuilt/dtbo.img),)
BOARD_PREBUILT_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/dtbo.img
BOARD_INCLUDE_RECOVERY_DTBO := true
endif
ifneq ($(wildcard $(DEVICE_PATH)/prebuilt/recovery_dtbo.img),)
BOARD_PREBUILT_RECOVERY_DTBOIMAGE := $(DEVICE_PATH)/prebuilt/recovery_dtbo.img
BOARD_INCLUDE_RECOVERY_DTBO := true
endif
else
BOARD_INCLUDE_RECOVERY_DTBO := true
TARGET_KERNEL_SOURCE := kernel/realme/nashc
TARGET_KERNEL_CONFIG := nashc_defconfig
TARGET_KERNEL_CLANG_COMPILE := true
TARGET_KERNEL_CLANG_VERSION := r547379
TARGET_KERNEL_NO_GCC := true
endif

BOARD_KERNEL_CMDLINE := bootopt=64S3,32N2,64N2
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_KERNEL_CMDLINE += printk.devkmsg=on
BOARD_KERNEL_CMDLINE += init_on_alloc=1

BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_MKBOOTIMG_ARGS += --dtb_offset $(BOARD_DTB_OFFSET)
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --board ""

# 128 MiB dedicated recovery partition; LZ4 gives fast boot and plenty of headroom.
BOARD_RAMDISK_USE_LZ4 := true

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072                   # 2048 * 64
BOARD_BOOTIMAGE_PARTITION_SIZE := 33554432         # 32 MiB (sdc42)
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 134217728    # 128 MiB (sdc1)
BOARD_CACHEIMAGE_PARTITION_SIZE := 452984832       # ~432 MiB (sdc48)
BOARD_DTBOIMG_PARTITION_SIZE := 8388608            # 8 MiB (sdc44)
BOARD_SUPER_PARTITION_SIZE := 10200547328          # ~9.5 GiB (sdc47)
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2147483648

BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USES_METADATA_PARTITION := true

# Dynamic Partitions
BOARD_SUPER_PARTITION_GROUPS := main
BOARD_MAIN_SIZE := 10196353024
BOARD_MAIN_PARTITION_LIST := system system_ext vendor product odm

BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs

TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_VENDOR := vendor
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext

# File Systems
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USES_MKE2FS := true
RECOVERY_SDCARD_ON_DATA := true
AERA_ENABLE_FS_COMPRESSION := true
AERA_INCLUDE_NTFS_3G := true
AERA_INCLUDE_FUSE_EXFAT := true
AERA_INCLUDE_FUSE_NTFS := true
AERA_NO_EXFAT_FUSE := true

# Crypto (Trustonic TEE + Keymaster 4.0 + FBE v2 inlinecrypt + metadata encryption)
AERA_INCLUDE_CRYPTO := true
AERA_INCLUDE_CRYPTO_FBE := true
AERA_INCLUDE_FBE_METADATA_DECRYPT := true
AERA_USE_FSCRYPT_POLICY := 2

# Anti-rollback placeholder values — prepdecrypt.sh overrides these from installed ROM
PLATFORM_VERSION := 99.87.36
PLATFORM_VERSION_LAST_STABLE := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
TARGET_RECOVERY_FSTAB := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
AERA_INCLUDE_FASTBOOTD := true
AERA_SKIP_ADDITIONAL_FSTAB := true
AERA_UI_ADAPTIVE_RESOLUTION := true
AERA_EXCLUDE_DEFAULT_USB_INIT := true
AERA_EXCLUDE_APEX := true
AERA_USE_TOOLBOX := true
AERA_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true
AERA_DEVICE_VERSION := Realme_8

# Display & Brightness (1080x2400 OLED; init.mt6785.power.rc writes 1000 on boot)
AERA_THEME := portrait_hdpi
AERA_FRAMERATE := 60
AERA_BRIGHTNESS_PATH := "/sys/class/leds/lcd-backlight/brightness"
# Verify actual max_brightness on device via: cat /sys/class/leds/lcd-backlight/max_brightness
AERA_MAX_BRIGHTNESS := 2047
AERA_DEFAULT_BRIGHTNESS := 1000
AERA_NO_SCREEN_BLANK := false

# Haptics (enable after verifying MTK vibrator node/service in recovery)
# AERA_NO_HAPTICS := true

# CPU thermal zone (verify which /sys/class/thermal/thermal_zoneX/type is mtktscpu)
# AERA_CUSTOM_CPU_TEMP_PATH := "/sys/class/thermal/thermal_zone0/temp"

# Tools
AERA_ENABLE_ALL_PARTITION_TOOLS := true
AERA_INCLUDE_LIBRESETPROP := true
AERA_INCLUDE_LPDUMP := true
AERA_INCLUDE_LPTOOLS := true
AERA_INCLUDE_REPACKTOOLS := true
AERA_INCLUDE_RESETPROP := true

# Debug / Logging
TARGET_USES_LOGD := true
AERA_INCLUDE_LOGCAT := true
TARGET_RECOVERY_DEVICE_MODULES += debuggerd strace
RECOVERY_BINARY_SOURCE_FILES += $(TARGET_OUT_EXECUTABLES)/debuggerd
RECOVERY_BINARY_SOURCE_FILES += $(TARGET_OUT_EXECUTABLES)/strace

# ION allocator library used by Mali / gralloc on Linux 4.19
# (Note: AERA's manifest ships AOSP system/memory/libion, not Lineage's legacy_impl fork.)
TARGET_RECOVERY_DEVICE_MODULES += libion

# Language
AERA_DEFAULT_LANGUAGE := en
AERA_EXTRA_LANGUAGES := true

# Verified Boot (matching device_realme_nashc)
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --set_hashtree_disabled_flag
BOARD_AVB_ALGORITHM := SHA256_RSA2048
BOARD_AVB_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA2048
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1
BOARD_AVB_RECOVERY_ADD_HASH_FOOTER_ARGS += --rollback_index 1 --rollback_index_location 1

# System prop
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/system.prop

# Root Manager is disabled in vendorsetup.sh (nashc runs Linux 4.19 non-GKI;
# AERA's bundled KSU/KSU-Next/SukiSU modules target GKI kernels only).
