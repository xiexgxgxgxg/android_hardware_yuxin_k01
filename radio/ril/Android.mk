LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),k01)

include $(CLEAR_VARS)

LOCAL_SRC_FILES := ril_k01_shim.cpp mtk_ril_compat.c

LOCAL_MODULE := libril_k01_shim
LOCAL_MODULE_TAGS := optional
LOCAL_PROPRIETARY_MODULE := true
LOCAL_MODULE_CLASS := SHARED_LIBRARIES
LOCAL_MULTILIB := 64

LOCAL_SHARED_LIBRARIES := liblog libcutils libdl
LOCAL_C_INCLUDES := hardware/ril/include

LOCAL_CFLAGS := -Wall -Wextra -Werror
LOCAL_LDFLAGS := -Wl,-z,global

include $(BUILD_SHARED_LIBRARY)
endif

# Keep the bridge ahead of the HIDL RIL so the factory callbacks reach it.
ifeq ($(TARGET_DEVICE),k01)
LOCAL_PATH := hardware/ril/rild
include $(CLEAR_VARS)
LOCAL_MODULE := k01-rild
LOCAL_MODULE_RELATIVE_PATH := hw
LOCAL_PROPRIETARY_MODULE := true
LOCAL_MULTILIB := 64
LOCAL_SRC_FILES := rild.c
LOCAL_CFLAGS := -DRIL_SHLIB -DANDROID_MULTI_SIM -DANDROID_SIM_COUNT_2
LOCAL_LDFLAGS := -Wl,--undefined=ifc_ccmni_md_cfg
LOCAL_SHARED_LIBRARIES := libril_k01_shim libcutils libdl liblog libril
LOCAL_WHOLE_STATIC_LIBRARIES := librilutils
include $(BUILD_EXECUTABLE)
endif
