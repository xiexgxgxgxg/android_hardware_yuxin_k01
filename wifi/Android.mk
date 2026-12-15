LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),k01)

include $(CLEAR_VARS)
LOCAL_MODULE := libwifi-hal-mt66xx
LOCAL_VENDOR_MODULE := true
LOCAL_SRC_FILES := wifi_hal.cpp
LOCAL_HEADER_LIBRARIES := libhardware_legacy_headers
LOCAL_SHARED_LIBRARIES := libcutils
LOCAL_CPPFLAGS := -Wall -Wextra -Werror
include $(BUILD_STATIC_LIBRARY)
endif
