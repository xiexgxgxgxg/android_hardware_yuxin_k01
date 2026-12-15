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
