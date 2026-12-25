#!/system/bin/sh
#
# prepdecrypt.sh for Realme 8 (RMX3085 / nashc / mt6785)
# Reads the installed ROM's OS version and security patch level from read-only
# dynamic partitions (system / vendor) BEFORE starting Trustonic Keymaster 4.0,
# preventing placeholder patch dates from upgrading or breaking keyblobs.
#

SCRIPTNAME="prepdecrypt"
LOGFILE="/tmp/recovery.log"

log_print() {
    echo "I:${SCRIPTNAME}: $1" >> "$LOGFILE"
}

find_resetprop() {
    for bin in /system/bin/resetprop /sbin/resetprop /vendor/bin/resetprop; do
        if [ -x "$bin" ]; then
            echo "$bin"
            return
        fi
    done
    echo "setprop"
}

SETPROP="$(find_resetprop)"

mount_ro_auto() {
    dev="$1"
    mp="$2"
    mkdir -p "$mp"
    mount -t erofs -o ro "$dev" "$mp" 2>/dev/null || mount -t ext4 -o ro "$dev" "$mp" 2>/dev/null
}

read_prop() {
    file="$1"
    key="$2"
    [ -f "$file" ] && grep "^${key}=" "$file" | head -n 1 | cut -d'=' -f2- | tr -d '\r'
}

finish() {
    if [ "$SYS_MOUNTED" = "1" ]; then
        umount "$TEMPSYS" 2>/dev/null
        rmdir "$TEMPSYS" 2>/dev/null
    fi
    if [ "$VEN_MOUNTED" = "1" ]; then
        umount "$TEMPVEN" 2>/dev/null
        rmdir "$TEMPVEN" 2>/dev/null
    fi
    setprop crypto.ready 1
    log_print "crypto.ready=$(getprop crypto.ready)"
    exit 0
}

log_print "Starting non-A/B prepdecrypt for nashc (using $SETPROP)"

SETPATCH="$(getprop prepdecrypt.setpatch)"
[ -z "$SETPATCH" ] && SETPATCH="true"

if [ "$SETPATCH" != "true" ]; then
    log_print "prepdecrypt.setpatch is not true; marking crypto.ready=1 without override"
    finish
fi

TEMPSYS="/tmp/aera_sys"
TEMPVEN="/tmp/aera_ven"
SYS_MOUNTED=0
VEN_MOUNTED=0

# Ensure logical partitions are mapped if not already present
if [ ! -e /dev/block/mapper/system ] && [ -x /system/bin/lptools ]; then
    /system/bin/lptools map system 2>/dev/null
fi
if [ ! -e /dev/block/mapper/vendor ] && [ -x /system/bin/lptools ]; then
    /system/bin/lptools map vendor 2>/dev/null
fi

if [ -e /dev/block/mapper/system ] && mount_ro_auto /dev/block/mapper/system "$TEMPSYS"; then
    SYS_MOUNTED=1
    SYS_PROP=""
    for candidate in \
        "$TEMPSYS/system/build.prop" \
        "$TEMPSYS/build.prop"; do
        if [ -f "$candidate" ]; then
            SYS_PROP="$candidate"
            break
        fi
    done

    if [ -n "$SYS_PROP" ]; then
        osver="$(read_prop "$SYS_PROP" "ro.build.version.release")"
        patch="$(read_prop "$SYS_PROP" "ro.build.version.security_patch")"
        if [ -n "$osver" ]; then
            "$SETPROP" ro.build.version.release "$osver"
            log_print "Set ro.build.version.release=$osver"
        fi
        if [ -n "$patch" ]; then
            "$SETPROP" ro.build.version.security_patch "$patch"
            log_print "Set ro.build.version.security_patch=$patch"
        fi
    else
        log_print "system build.prop not found under $TEMPSYS"
    fi
else
    log_print "Unable to mount /dev/block/mapper/system read-only"
fi

if [ -e /dev/block/mapper/vendor ] && mount_ro_auto /dev/block/mapper/vendor "$TEMPVEN"; then
    VEN_MOUNTED=1
    VEN_PROP="$TEMPVEN/build.prop"
    if [ -f "$VEN_PROP" ]; then
        vpatch="$(read_prop "$VEN_PROP" "ro.vendor.build.security_patch")"
        [ -z "$vpatch" ] && vpatch="$(read_prop "$VEN_PROP" "ro.build.version.security_patch")"
        if [ -n "$vpatch" ]; then
            "$SETPROP" ro.vendor.build.security_patch "$vpatch"
            log_print "Set ro.vendor.build.security_patch=$vpatch"
        fi
    else
        log_print "vendor build.prop not found under $TEMPVEN"
    fi
else
    log_print "Unable to mount /dev/block/mapper/vendor read-only"
fi

finish
