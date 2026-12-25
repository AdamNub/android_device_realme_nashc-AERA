# Prebuilt kernel images (optional)

`BoardConfig.mk` checks for prebuilt kernel assets in this directory first:

- `Image.gz` — kernel image built from `AdamNub/android_kernel_realme_nashc` (`nashc_defconfig`) or extracted from a known-good `boot.img`/`recovery.img`
- `dtb.img` — device tree blob (boot header v2)
- `dtbo.img` / `recovery_dtbo.img` — separated DTBO image

If `prebuilt/Image.gz` is absent, `BoardConfig.mk` automatically falls back to building inline from:
```
TARGET_KERNEL_SOURCE := kernel/realme/nashc
TARGET_KERNEL_CONFIG := nashc_defconfig
```
