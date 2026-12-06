#
# Copyright (C) 2025 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Configure base.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Configure core_64_bit_only.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# Configure virtual_ab compression.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression_with_xor.mk)

# Configure emulated_storage.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Configure twrp common.mk
$(call inherit-product, vendor/twrp/config/common.mk)

# API levels
BOARD_SHIPPING_API_LEVEL         := 202404
BOARD_API_LEVEL_PROP_OVERRIDE    := 202404
PRODUCT_SHIPPING_API_LEVEL       := 36
PRODUCT_SHIPPING_VENDOR_API_LEVEL := 202404
PRODUCT_TARGET_VNDK_VERSION      := 35

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Kernel
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS   := false
PRODUCT_ENABLE_UFFD_GC                          := true
PRODUCT_MAX_PAGE_SIZE_SUPPORTED                 := 4096

# OTA certs
#PRODUCT_EXTRA_RECOVERY_KEYS += \
#	$(DEVICE_PATH)/security/local_OTA \
#	$(DEVICE_PATH)/security/special_OTA

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += $(DEVICE_PATH)
