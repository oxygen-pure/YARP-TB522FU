#
# Copyright (C) 2025 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Building with minimal manifest
ALLOW_MISSING_DEPENDENCIES                      := true
BUILD_BROKEN_DUP_RULES                          := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES    := true

BUILD_BROKEN_NINJA_USES_ENV_VARS    += RTIC_MPGEN
BUILD_BROKEN_PLUGIN_VALIDATION      := soong-libaosprecovery_defaults soong-libguitwrp_defaults soong-libminuitwrp_defaults soong-vold_defaults

# Architecture
TARGET_ARCH                 := arm64
TARGET_ARCH_VARIANT         := armv8-a
TARGET_CPU_ABI              := arm64-v8a
TARGET_CPU_VARIANT          := oryon

# A/B
AB_OTA_PARTITIONS := \
    boot \
    dataext \
    init_boot \
    vendor_boot \
    dtbo \
    pvmfw \
    odm \
    product \
    system \
    system_ext \
    system_dlkm \
    vbmeta \
    vbmeta_system \
    vendor \
    vendor_dlkm \
    recovery

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := sun

# Crypto
BOARD_USES_METADATA_PARTITION   := true
TW_INCLUDE_CRYPTO               := true
#TW_INCLUDE_OMAPI                := true
#TW_OMAPI_UUID                   := 636F6D2E6E78702E7365637572697479 

# Debug
TARGET_USES_LOGD                := true
TWRP_INCLUDE_LOGCAT             := true
TARGET_RECOVERY_DEVICE_MODULES  += debuggerd
TARGET_RECOVERY_DEVICE_MODULES  += strace
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/debuggerd
RECOVERY_BINARY_SOURCE_FILES    += $(TARGET_OUT_EXECUTABLES)/strace

# File systems
TARGET_USERIMAGES_USE_F2FS := true
TW_USE_DMCTL               := true

# Init
#TARGET_INIT_VENDOR_LIB          := //$(DEVICE_PATH):libinit_oplus_sm87xx
#TARGET_RECOVERY_DEVICE_MODULES  := libinit_oplus_sm87xx

# Kernel
BOARD_KERNEL_IMAGE_NAME     := Image
BOARD_BOOT_HEADER_VERSION   := 4
BOARD_KERNEL_PAGESIZE       := 4096
BOARD_MKBOOTIMG_ARGS        += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS        += --pagesize $(BOARD_KERNEL_PAGESIZE)

BOARD_RAMDISK_USE_LZ4       := true

# Partitions
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED  := true
BOARD_RECOVERYIMAGE_PARTITION_SIZE      := 0x6400000

BOARD_SUPER_PARTITION_SIZE := 24696061952
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := system system_ext product vendor vendor_dlkm system_dlkm odm
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 24691867648

BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_ODM             := odm
TARGET_COPY_OUT_VENDOR          := vendor

# Platform
TARGET_BOARD_PLATFORM := sun
QCOM_BOARD_PLATFORMS  += sun

# Recovery
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE    := true
TARGET_RECOVERY_PIXEL_FORMAT                := RGBX_8888
TW_INCLUDE_FASTBOOTD                        := true

# Tool
TW_ENABLE_ALL_PARTITION_TOOLS := true
TW_INCLUDE_7ZA                := true
TW_INCLUDE_REPACKTOOLS        := true
TW_INCLUDE_RESETPROP          := true
TW_USE_TOOLBOX                := true

# TWRP display
TARGET_SCREEN_WIDTH     := 3840
TARGET_SCREEN_HEIGHT    := 2560
TW_BRIGHTNESS_PATH      := /sys/class/backlight/panel0-backlight/brightness
TW_DEFAULT_BRIGHTNESS   := 1102
TW_FRAMERATE            := 60
TW_MAX_BRIGHTNESS       := 4095
TW_SCREEN_BLANK_ON_BOOT := true
ifeq ($(USE_PORTRAIT),true)
RECOVERY_TOUCHSCREEN_FLIP_Y := false
RECOVERY_TOUCHSCREEN_SWAP_XY := false
TW_THEME                     := portrait_hdpi
TW_ROTATION                  := 270
else
RECOVERY_TOUCHSCREEN_FLIP_Y := true
RECOVERY_TOUCHSCREEN_SWAP_XY := true
TW_THEME                     := landscape_hdpi
TW_ROTATION                  := 0
endif

# TWRP file system
RECOVERY_SDCARD_ON_DATA     := true
TARGET_USES_MKE2FS          := true
TW_ENABLE_FS_COMPRESSION    := true
TW_INCLUDE_FUSE_EXFAT       := true
TW_INCLUDE_FUSE_NTFS        := true
TW_INCLUDE_NTFS_3G          := true
# Kernel has native exfat (stock SD is exFAT); prefer kernel driver over FUSE
TW_NO_EXFAT_FUSE            := true
TW_EXTERNAL_STORAGE_PATH    := /external_sd
TW_EXTERNAL_STORAGE_MOUNT_POINT := /external_sd

# Version
PLATFORM_VERSION                := 99.87.36
PLATFORM_VERSION_LAST_STABLE    := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH         := 2099-12-31
VENDOR_SECURITY_PATCH           := $(PLATFORM_SECURITY_PATCH)
ifeq ($(TW_DEVICE_VERSION),)
TW_DEVICE_VERSION               := TB522FU-coolapk@lwky
endif

# Verified Boot
BOARD_AVB_ENABLE := true
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 0

# Other TWRP Configurations
#
# The stock `unzip` shipped in recovery is ziptool (system/libziparchive) and
# its `unzip -p` allocates the whole uncompressed entry in RAM before writing
# it out.  ZIP64 entries larger than 4GB (e.g. a single images/super.img.zst)
# therefore fail with bad_alloc / OOM and get truncated.
#
# Replace it with a 7za-based wrapper (7za streams ZIP64 >4GB entries).  The
# wrapper is staged under recovery/root/system/bin/unzip7za; the ramdisk copy
# step (cp -rf of recovery/root) would otherwise clobber the ziptool binary via
# the `unzip` symlink, so we drop the symlink and install the script here, as
# the last step before the recovery ramdisk is packed.
# TARGET_RECOVERY_ROOT_OUT is defined after BoardConfig.mk is parsed, so use
# PRODUCT_OUT (already defined here) + the fixed "recovery" copy dir instead.
BOARD_RECOVERY_IMAGE_PREPARE += \
    rm -f $(PRODUCT_OUT)/recovery/root/system/bin/unzip && \
    cp $(TARGET_DEVICE_DIR)/recovery/root/system/bin/unzip7za $(PRODUCT_OUT)/recovery/root/system/bin/unzip && \
    chmod 0755 $(PRODUCT_OUT)/recovery/root/system/bin/unzip && \
    rm -f $(PRODUCT_OUT)/recovery/root/vendor/etc/init/android.hardware.*.rc \
          $(PRODUCT_OUT)/recovery/root/vendor/etc/init/hlosminkdaemon.rc \
          $(PRODUCT_OUT)/recovery/root/vendor/etc/init/init.spdaemon.rc \
          $(PRODUCT_OUT)/recovery/root/vendor/etc/init/prepdecrypt.rc \
          $(PRODUCT_OUT)/recovery/root/vendor/etc/init/qseecomd.rc && \
    chmod 0755 $(PRODUCT_OUT)/recovery/root/vendor/bin/hw/* && \
    sed -i 's|^service recovery /system/bin/recovery$$|service recovery /system/bin/sh /system/bin/recovery-wrapper.sh|' \
        $(PRODUCT_OUT)/recovery/root/system/etc/init/hw/init.rc

TARGET_RECOVERY_QCOM_RTC_FIX            := true
TW_EXCLUDE_APEX                         := true
TW_EXCLUDE_DEFAULT_USB_INIT             := true
TW_EXTRA_LANGUAGES                      := true
TW_LOAD_VENDOR_MODULES                  := "adsp_loader_dlkm.ko spcom.ko spss_utils.ko"
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI      := true
TW_NO_SCREEN_BLANK                      := true
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID  := true
TW_NO_NETWORK                           := true
TW_HAS_EDL_MODE                         := true
