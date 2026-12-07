LOCAL_PATH := device/acer/t482l

# Acer One 8 T4-82L device configuration.
$(call inherit-product, vendor/acer/AcerOne8T482L/AcerOne8T482L-vendor.mk)
LOCAL_PATH := device/acer/t482l

PRODUCT_CHARACTERISTICS := tablet
PRODUCT_AAPT_CONFIG := normal large xlarge
PRODUCT_AAPT_PREF_CONFIG := 213dpi

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/fstab.mt6761:root/fstab.mt6761
