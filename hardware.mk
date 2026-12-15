K01_HW_PATH := hardware/yuxin/k01
PRODUCT_COPY_FILES += \
    $(K01_HW_PATH)/input/mtk-kpd.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/mtk-kpd.kl \
    $(K01_HW_PATH)/input/mtk-tpd.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/mtk-tpd.kl \
    $(K01_HW_PATH)/input/mtk-tpd.idc:$(TARGET_COPY_OUT_VENDOR)/usr/idc/mtk-tpd.idc

PRODUCT_PACKAGES += \
    android.hardware.light@2.0-impl \
    android.hardware.light@2.0-service \
    android.hardware.memtrack@1.0-impl \
    android.hardware.memtrack@1.0-service
PRODUCT_PACKAGES += android.hardware.bluetooth@1.0-service.k01 libbtnvm
PRODUCT_PACKAGES += k01_md_gate libril_k01_shim k01-rild
