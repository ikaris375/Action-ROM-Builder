$(call inherit-product, vendor/lineage/config/common_full_phone.mk)
$(call inherit-product, device/acer/t482l/device.mk)

PRODUCT_NAME := lineage_t482l
PRODUCT_DEVICE := t482l
PRODUCT_BRAND := Acer
PRODUCT_MODEL := Acer One 8 T4-82L
PRODUCT_MANUFACTURER := Acer
PRODUCT_SHIPPING_API_LEVEL := 29
PRODUCT_GMS_CLIENTID_BASE := android-acer
PRODUCT_RESTRICT_VENDOR_FILES := false
PRODUCT_USE_DYNAMIC_PARTITIONS := true
