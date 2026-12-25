#
# Copyright (C) 2026 The LineageOS Project
# Copyright (C) 2026 AERA Recovery Project contributors
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/realme/nashc

# Shipping API level (Realme 8 launched on Android 11)
BOARD_SHIPPING_API_LEVEL := 30
PRODUCT_SHIPPING_API_LEVEL := 30

# Dynamic Partitions & fastbootd
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

PRODUCT_PACKAGES += \
    fastbootd \
    lpflash \
    lpmake \
    lpunpack

# Preloader block device helper for MediaTek UFS
PRODUCT_PACKAGES += \
    create_pl_dev.recovery

# Gatekeeper HAL service (pairs with bundled vendor libMcGatekeeper.so / gatekeeper.trustonic.so)
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0-impl \
    android.hardware.gatekeeper@1.0-service

# Graphics / Allocator / ION dependencies for Mali Valhall r32p1
PRODUCT_PACKAGES += \
    libion \
    libdmabufheap \
    libdrm \
    android.hardware.graphics.allocator@4.0 \
    android.hardware.graphics.mapper@4.0

# Recovery health HAL (if available in manifest)
PRODUCT_PACKAGES += \
    android.hardware.health-service.mediatek-recovery

# Vendor properties needed by Mali EGL, Trustonic TEE, and MTK WMT Wi-Fi
PRODUCT_VENDOR_PROPERTIES += \
    ro.hardware.egl=mali \
    ro.opengles.version=196610 \
    ro.hardware.kmsetkey=trustonic \
    ro.hardware.gatekeeper=trustonic \
    ro.vendor.mtk_trustonic_tee_support=1 \
    ro.vendor.connsys.dedicated.log.port=bt,wifi,gps,mcu \
    persist.vendor.connsys.chipid=-1

# Legacy 4.19 kernel: disable VINTF kernel check and UFFD GC
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
PRODUCT_ENABLE_UFFD_GC := false

# Soong namespaces
# Requires hardware/mediatek from:
#   https://github.com/pradeepdhibar/android_hardware_mediatek (branch: lineage-23.2-nashc)
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH) \
    hardware/mediatek

# Inherit AERA product configuration
$(call inherit-product, $(LOCAL_PATH)/aera_nashc.mk)
