#
# WARNING: UNTESTED WORK IN PROGRESS
#
# TWRP device tree for Mito T10 (MT6582). Source-build path only.
# The currently working recovery on this device is a prebuilt TWRP 3.1.1
# binary, NOT a build of this tree.
#

LOCAL_PATH := device/mito/MITOT10_twrp

# Board
TARGET_BOARD_PLATFORM := mt6582
MTK_BOARD_PLATFORMS := mt6582
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_SMP := true
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_ARCH_VARIANT_CPU := cortex-a7
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_MEMCPY_OPT_DISABLE := true

# Storage allocations
# Verified: MT6582_Android_scatter.txt + /proc/dumchar_info on the device.
# boot and recovery are 6 MiB, which is the binding constraint here.
BOARD_BOOTIMAGE_PARTITION_SIZE := 6291456
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 6291456
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 1073741824
BOARD_USERDATAIMAGE_PARTITION_SIZE := 4964334592
BOARD_CACHEIMAGE_PARTITION_SIZE := 536870912
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072

# Kernel: prebuilt zImage, XZ compressed so it fits the 6 MiB partition.
# Load addresses verified against the stock boot.img header.
TARGET_PREBUILT_KERNEL := device/mito/MITOT10_twrp/prebuilt/kernel
BOARD_KERNEL_CMDLINE :=
BOARD_MKBOOTIMG_ARGS := --pagesize 2048 --base 0x10000000 \
    --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
    --second_offset 0x00f00000 --tags_offset 0x00000100
BOARD_KERNEL_PAGESIZE := 2048

# The stock and TWRP images for this device carry a 512-byte MTK header in
# front of both kernel and ramdisk. Reuse the same wrapper as the ROM tree.
BOARD_CUSTOM_BOOTIMG_MK := device/mito/MITOT10_los16/mkbootimg.mk

# Recovery
TARGET_RECOVERY_PIXEL_FORMAT := "RGBA_8888"
RECOVERY_GRAPHICS_USE_LINELENGTH := true
TARGET_RECOVERY_FSTAB := device/mito/MITOT10_twrp/recovery/root/etc/twrp.fstab
BOARD_SUPPRESS_EMMC_WIPE := true
BOARD_SUPPRESS_SECURE_ERASE := true
BOARD_USES_MMCUTILS := true
BOARD_CHARGER_SHOW_PERCENTAGE := true
BOARD_HAS_NO_MISC_PARTITION := false

# Mito T10 HAS a misc partition at 0x2f80000, 512 KiB. This differs from
# several MT6582 peer devices (e.g. LG Magna) that set it to true. Keep it
# false here.

# TWRP
HAVE_SELINUX := true
RECOVERY_SDCARD_ON_DATA := true
TW_THEME := landscape_mdpi
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 80
TW_DEFAULT_LANGUAGE := en
TW_EXCLUDE_SUPERSU := true
TW_USE_MODEL_HARDWARE_ID_FOR_DEVICE_ID := true
TW_INCLUDE_CRYPTO := true
TW_CRYPTO_FS_TYPE := "ext4"
TW_CRYPTO_MNT_POINT := "/data"
TW_CRYPTO_FS_OPTIONS := "nosuid,nodev,noatime,discard,noauto_da_alloc,data=ordered"

# Storage paths (from the working prebuilt TWRP for this device)
TW_INTERNAL_STORAGE_PATH := "/data/media"
TW_INTERNAL_STORAGE_MOUNT_POINT := "data"
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_DEFAULT_EXTERNAL_STORAGE := true
TW_NO_REBOOT_BOOTLOADER := true
TW_EXCLUDE_MTP := true

# Sysfs paths: carried over from the prebuilt TWRP build for this device.
# NOT independently verified against the device's kernel sysfs layout.
BACKLIGHT_PATH := "/sys/class/leds/lcd-backlight/brightness"
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_CUSTOM_CPU_TEMP_PATH := /sys/devices/virtual/thermal/thermal_zone1/temp
TARGET_USE_CUSTOM_LUN_FILE_PATH := /sys/devices/platform/mt_usb/musb-hdrc.0/gadget/lun0/file

# Misc
RECOVERY_VARIANT := twrp
TARGET_USERIMAGES_USE_EXT4 := true
