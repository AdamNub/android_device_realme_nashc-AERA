#
# Copyright (C) 2026 The Android Open Source Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit base recovery product makefiles
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/non_ab_device.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit nashc device configuration
$(call inherit-product, device/realme/nashc/device.mk)

PRODUCT_DEVICE := nashc
PRODUCT_NAME := twrp_nashc
PRODUCT_BRAND := Realme
PRODUCT_MODEL := RMX3085
PRODUCT_MANUFACTURER := realme
PRODUCT_RELEASE_NAME := nashc

PRODUCT_GMS_CLIENTID_BASE := android-realme

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildFingerprint=realme/RMX3085/RMX3085L1:13/SP1A.210812.016/R.1913398-178f6:user/release-keys \
    DeviceName=RMX3085L1 \
    DeviceProduct=RMX3085 \
    SystemDevice=RMX3085L1 \
    SystemName=RMX3085

# Status bar icon alignment
AERA_STATUS_ICONS_ALIGN := center
