#
# Copyright (C) 2026 AERA Recovery Project contributors
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Guarded vendor packaging exports for Realme 8 (nashc).
# Usage:
#   export AERA_BUILD_DEVICE=nashc
#   source build/envsetup.sh
#   lunch twrp_nashc-bp2a-eng
#   mka adbd recoveryimage
#

FDEVICE="nashc"

aera_get_target_device() {
    local script_path
    script_path="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
    if echo "$script_path" | grep -qw "$FDEVICE"; then
        AERA_BUILD_DEVICE="$FDEVICE"
    elif echo "$0" | grep -qw "$FDEVICE"; then
        AERA_BUILD_DEVICE="$FDEVICE"
    fi
}

if [ -z "$1" ] && [ -z "$AERA_BUILD_DEVICE" ]; then
    aera_get_target_device
fi

if [ "$1" = "$FDEVICE" ] || [ "$AERA_BUILD_DEVICE" = "$FDEVICE" ]; then
    export LC_ALL="C"

    # Device is non-A/B with dynamic partitions and a dedicated recovery partition
    export AERA_AB_DEVICE=0
    export AERA_VIRTUAL_AB_DEVICE=0

    # Build identity
    export AERA_PRODUCT_PREFIX=AERA
    export AERA_BUILD_STATUS=Unofficial
    export AERA_BUILD_TYPE=Beta
    export AERA_VANILLA_BUILD=1
    unset AERA_MAINTAINER_PATCH_VERSION
    unset AERA_VARIANT

    # Device aliases
    export TARGET_DEVICE_ALT="RMX3085L1,RMX3085,nashc"
    export AERA_TARGET_DEVICES="$TARGET_DEVICE_ALT"

    # Optional features
    # Disabled because nashc runs Linux 4.19 non-GKI (AERA's bundled KSU modules are GKI-only).
    export AERA_ENABLE_ROOT_MANAGER=0
    export AERA_ENABLE_MOBILE_DATA=0

    # Settings persistence
    export AERA_ALLOW_EARLY_SETTINGS_LOAD=1
    export AERA_SETTINGS_ROOT_DIRECTORY=/data/recovery
    export AERA_MISCELLANEOUS_ROOT_DIRECTORY=/sdcard

    # Bundled binaries & packaging utilities
    export AERA_USE_TAR_BINARY=1
    export AERA_USE_SED_BINARY=1
    export AERA_USE_LZ4_BINARY=1
    export AERA_USE_ZSTD_BINARY=1
    export AERA_USE_DATE_BINARY=1
    export AERA_USE_GREP_BINARY=1
    export AERA_USE_BUSYBOX_BINARY=1
    export AERA_USE_XZ_UTILS=1
    export AERA_USE_DMSETUP=1
    export AERA_USE_FSCK_EROFS_BINARY=1
    export AERA_USE_PATCHELF_BINARY=1
    export AERA_USE_UPDATED_MAGISKBOOT=1
    export AERA_DELETE_MAGISK_ADDON=1
    export AERA_DELETE_AROMAFM=1
fi
