# OrangeFox R12 (fox_12.1) build environment variables for Samsung SM-T225 (gta7lite)
# Source this file before running `lunch twrp_gta7lite-eng`.

export LC_ALL="C"
export ALLOW_MISSING_DEPENDENCIES=true
export FOX_BUILD_DEVICE="gta7lite"
export FOX_DEVICE_MODEL="SM-T225"
export FOX_TARGET_DEVICES="gta7lite,SM-T225"

export FOX_BUILD_TYPE="${FOX_BUILD_TYPE:-Unofficial}"
export OF_MAINTAINER="${OF_MAINTAINER:-Community}"
export FOX_VARIANT="${FOX_VARIANT:-OneUI6}"

# Samsung MediaTek (mt6765) A-only with dedicated recovery partition
# bootimg.mk already appends SEANDROIDENFORCE before AVB hash footer, so leave FOX_USE_SAMSUNG_SPECIAL unset.
export FOX_SAMSUNG_DEVICE=1
export FOX_AB_DEVICE=0
export FOX_VIRTUAL_AB_DEVICE=0
export FOX_RECOVERY_INSTALL_PARTITION="/dev/block/platform/bootdevice/by-name/recovery"
export FOX_RECOVERY_BOOT_PARTITION="/dev/block/platform/bootdevice/by-name/boot"
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"

# Keep image compact for 37 MB recovery partition (38797312 bytes)
export OF_USE_LZMA_COMPRESSION=1
export FOX_DELETE_AROMAFM=1
export FOX_EXCLUDE_NANO_EDITOR=1
export FOX_DRASTIC_SIZE_REDUCTION="${FOX_DRASTIC_SIZE_REDUCTION:-0}"

# Features and binaries
export OF_USE_MAGISKBOOT=1
export OF_USE_MAGISKBOOT_FOR_ALL_PATCHES=1
export FOX_USE_NANO_EDITOR=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_SED_BINARY=1
export FOX_USE_XZ_UTILS=1
export FOX_USE_ZSTD_BINARY=1
export FOX_USE_BASH_SHELL=1
export FOX_ASH_IS_BASH=1
export FOX_USE_GREP_BINARY=1

# Display & hardware (800x1340 tablet, no notch, no rear LED flash)
export OF_SCREEN_H=1340
export OF_STATUS_H=48
export OF_STATUS_INDENT_LEFT=24
export OF_STATUS_INDENT_RIGHT=24
export OF_HIDE_NOTCH=0
export OF_ALLOW_DISABLE_NAVBAR=0
export OF_FLASHLIGHT_ENABLE=0
export OF_USE_SAMSUNG_HAPTICS=1

# Compatibility / anti-rollback (non-MIUI Samsung device)
export OF_DISABLE_OTA_MENU=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_NO_MIUI_PATCH_WARNING=1
export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
export FOX_BUGGED_AOSP_ARB_WORKAROUND="1700000000"
