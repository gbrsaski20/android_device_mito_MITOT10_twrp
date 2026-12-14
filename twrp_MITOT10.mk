$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# WARNING: UNTESTED WORK IN PROGRESS

PRODUCT_NAME := twrp_MITOT10
PRODUCT_DEVICE := MITOT10_twrp
PRODUCT_BRAND := MITO
PRODUCT_MODEL := MITO T10
PRODUCT_MANUFACTURER := MITO

PRODUCT_COPY_FILES += \
    device/mito/MITOT10_twrp/recovery/root/etc/twrp.fstab:recovery/root/etc/twrp.fstab
