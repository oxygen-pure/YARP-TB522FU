#
# Copyright (C) 2025 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/lenovo/TB522FU

# Inherit from device.mk configuration
$(call inherit-product, $(DEVICE_PATH)/device.mk)

## Device identifier
PRODUCT_DEVICE       := TB522FU
PRODUCT_NAME         := twrp_TB522FU
PRODUCT_BRAND        := Lenovo
PRODUCT_MODEL        := TB522FU
PRODUCT_MANUFACTURER := LENOVO

# Theme
TW_STATUS_ICONS_ALIGN := center
