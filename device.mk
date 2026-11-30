#
# Copyright (C) 2025 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from xiaomi sm8550-common
$(call inherit-product, device/xiaomi/sm8550-common/common.mk)

# Use the kernel's predefined effects; sheng firmware has no Xiaomi effect-stream files.
$(call soong_config_set,qti_vibrator,effect_lib,libqtivibratoreffect)
$(call soong_config_set_bool,qti_vibrator,use_effect_stream,false)

# Inherit from the proprietary version
$(call inherit-product, vendor/xiaomi/sheng/sheng-vendor.mk)

PRODUCT_CHARACTERISTICS := tablet

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/mixer_paths_kalama_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_kalama/mixer_paths_kalama_mtp.xml \
    $(LOCAL_PATH)/configs/audio/resourcemanager_kalama_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_kalama/resourcemanager_kalama_mtp.xml \
    $(LOCAL_PATH)/configs/audio/odm/sku_kalama/mixer_paths_kalama_mtp.xml:$(TARGET_COPY_OUT_ODM)/etc/audio/sku_kalama/mixer_paths_kalama_mtp.xml \
    $(LOCAL_PATH)/configs/audio/odm/sku_kalama/mixer_paths_overlay_dynamic.xml:$(TARGET_COPY_OUT_ODM)/etc/audio/sku_kalama/mixer_paths_overlay_dynamic.xml \
    $(LOCAL_PATH)/configs/audio/odm/sku_kalama/mixer_paths_overlay_static.xml:$(TARGET_COPY_OUT_ODM)/etc/audio/sku_kalama/mixer_paths_overlay_static.xml \
    $(LOCAL_PATH)/configs/audio/odm/sku_kalama/resourcemanager_kalama_mtp.xml:$(TARGET_COPY_OUT_ODM)/etc/audio/sku_kalama/resourcemanager_kalama_mtp.xml

# IFAAService
PRODUCT_PACKAGES += \
    IFAAService
    
# Keylayout
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/keylayout/NVTCapacitiveTouchScreen.idc:$(TARGET_COPY_OUT_ODM)/usr/idc/NVTCapacitiveTouchScreen.idc \
    $(LOCAL_PATH)/configs/keylayout/NVTCapacitivePenP81c.idc:$(TARGET_COPY_OUT_ODM)/usr/idc/NVTCapacitivePenP81c.idc \
    $(LOCAL_PATH)/configs/keylayout/NVTCapacitivePenM80p.idc:$(TARGET_COPY_OUT_ODM)/usr/idc/NVTCapacitivePenM80p.idc

# Overlay
PRODUCT_PACKAGES += \
    FrameworkResOverlaySheng \
    Launcher3OverlaySheng \
    SettingsOverlaySheng \
    SettingsProviderResSheng \
    SystemUIOverlaySheng \
    WifiResSheng

# Pen
PRODUCT_PACKAGES += \
    XiaomiPen

# Permission
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/sheng_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/sheng_hardware.xml

# Peripheral Manager
PRODUCT_PACKAGES += \
    XiaomiPeripheralManager

# Recovery
$(call soong_config_set_bool,recovery,target_recovery_uses_qti_drm,true)

# Rootdir
PRODUCT_PACKAGES += \
    init.device.rc

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/init/vendor.xiaomi.hw.touchfeature@1.0-service.rc:$(TARGET_COPY_OUT_ODM)/etc/init/vendor.xiaomi.hw.touchfeature@1.0-service.rc

# Properties
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/properties/odm_CN.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_CN.prop \
    $(LOCAL_PATH)/properties/odm_GL.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_GL.prop

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Stock display stack (prebuilt-display/, moved out of hardware/qcom-caf/sm8550/display)
# Install every stock SDM/gralloc library explicitly: the prebuilt composer has
# no declared shared_libs, so nothing would pull these in on its own.
PRODUCT_PACKAGES += \
    libsdmcore \
    libsdmdal \
    libsdmutils \
    libqservice \
    libdisplaydebug \
    libgpu_tonemapper \
    libhistogram \
    libdisplayconfig.qti \
    libgralloc.qti \
    libgrallocutils \
    libdrmutils \
    libsdedrm

# Stock composer-service init/VINTF (source module's are not installed when using the prebuilt stack)
PRODUCT_PACKAGES += \
    vendor.qti.hardware.display.composer-service-rc \
    vendor.qti.hardware.display.composer-service-vintf
PRODUCT_PACKAGES += displayfeature.default
PRODUCT_PACKAGES += libstagefright_foundation-v33
PRODUCT_PACKAGES += vendor.xiaomi.hardware.displayfeature@1.0 libstagefright-foundation-v33-vendor
# composer-service needs the displayfeature HIDL lib on the vendor search path
PRODUCT_COPY_FILES += $(LOCAL_PATH)/prebuilt-display/lib64/vendor.xiaomi.hardware.displayfeature@1.0.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.xiaomi.hardware.displayfeature@1.0.so
# composer-service dependencies shipped from stock vendor
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-display/lib64/vendor.qti.hardware.display.composer@3.0.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.display.composer@3.0.so \
    $(LOCAL_PATH)/prebuilt-display/lib64/vendor.qti.hardware.display.composer@3.1.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.display.composer@3.1.so \
    $(LOCAL_PATH)/prebuilt-display/lib64/vendor.qti.hardware.display.config-V4-ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.display.config-V4-ndk.so
# Lights HAL + Xiaomi displayfeature stack (brightness / screen on-off path)
PRODUCT_PACKAGES += \
    android.hardware.light-service.xiaomi \
    light-service-xiaomi-rc \
    light-service-xiaomi-vintf \
    vendor.xiaomi.hardware.displayfeature@1.0-service \
    displayfeature-service-rc \
    displayfeature-service-vintf \
    xiaomi-displayfeature-helper

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-display/lib64/android.hardware.light-V2-ndk.so:$(TARGET_COPY_OUT_VENDOR)/lib64/android.hardware.light-V2-ndk.so \
    $(LOCAL_PATH)/prebuilt-display/lib64/libgui_vendor.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libgui_vendor.so
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libtruetone.so:$(TARGET_COPY_OUT_ODM)/lib64/libtruetone.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libpaperMode.so:$(TARGET_COPY_OUT_ODM)/lib64/libpaperMode.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libcolortempmode.so:$(TARGET_COPY_OUT_ODM)/lib64/libcolortempmode.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libflatmode.so:$(TARGET_COPY_OUT_ODM)/lib64/libflatmode.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libsre.so:$(TARGET_COPY_OUT_ODM)/lib64/libsre.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libdither.so:$(TARGET_COPY_OUT_ODM)/lib64/libdither.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libhistprocess.so:$(TARGET_COPY_OUT_ODM)/lib64/libhistprocess.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libdisplaylog.so:$(TARGET_COPY_OUT_ODM)/lib64/libdisplaylog.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libdisplaycount.so:$(TARGET_COPY_OUT_ODM)/lib64/libdisplaycount.so \
    $(LOCAL_PATH)/prebuilt-display/odmlib64/libadaptivehdr.so:$(TARGET_COPY_OUT_ODM)/lib64/libadaptivehdr.so
# displayfeature stack (needed by /vendor/bin/displayfeature)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-display/lib64/libdisplayfeature.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libdisplayfeature.so \
    $(LOCAL_PATH)/prebuilt-display/lib64/libdisplayfeatureservice.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libdisplayfeatureservice.so
PRODUCT_PACKAGES += displayfeature-hidl-impl
PRODUCT_COPY_FILES += $(LOCAL_PATH)/prebuilt-display/lib64/libgui.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libgui.so

# Stock prebuilt audio HAL (supports ODM mixer overlays; source HAL aborts on stock configs)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-audio/hw/audio.primary.kalama.so:$(TARGET_COPY_OUT_VENDOR)/lib64/hw/audio.primary.kalama.so \
    $(LOCAL_PATH)/prebuilt-audio/hw/gyro_fusion_interface.so:$(TARGET_COPY_OUT_VENDOR)/lib64/hw/gyro_fusion_interface.so \
    $(LOCAL_PATH)/prebuilt-audio/libaudiocloudctrl.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libaudiocloudctrl.so \
    $(LOCAL_PATH)/prebuilt-audio/libmispowerop.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libmispowerop.so \
    $(LOCAL_PATH)/prebuilt-audio/libmisfpsop.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libmisfpsop.so

# Stock AGM/PAL stack matching the prebuilt audio HAL
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/prebuilt-audio/libagm.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libagm.so \
    $(LOCAL_PATH)/prebuilt-audio/libagmclient.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libagmclient.so \
    $(LOCAL_PATH)/prebuilt-audio/libar-acdb.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libar-acdb.so \
    $(LOCAL_PATH)/prebuilt-audio/libar-gpr.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libar-gpr.so \
    $(LOCAL_PATH)/prebuilt-audio/libar-gsl.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libar-gsl.so \
    $(LOCAL_PATH)/prebuilt-audio/libar-pal.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libar-pal.so \
    $(LOCAL_PATH)/prebuilt-audio/libats.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libats.so \
    $(LOCAL_PATH)/prebuilt-audio/liblx-ar_util.so:$(TARGET_COPY_OUT_VENDOR)/lib64/liblx-ar_util.so \
    $(LOCAL_PATH)/prebuilt-audio/liblx-osal.so:$(TARGET_COPY_OUT_VENDOR)/lib64/liblx-osal.so \
    $(LOCAL_PATH)/prebuilt-audio/vendor.qti.hardware.AGMIPC@1.0-impl.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.AGMIPC@1.0-impl.so \
    $(LOCAL_PATH)/prebuilt-audio/vendor.qti.hardware.pal@1.0-impl.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.pal@1.0-impl.so \
    $(LOCAL_PATH)/prebuilt-audio/vendor.qti.hardware.AGMIPC@1.0.so:$(TARGET_COPY_OUT_VENDOR)/lib64/vendor.qti.hardware.AGMIPC@1.0.so \
    $(LOCAL_PATH)/prebuilt-audio/libaudioroute.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libaudioroute.so \
    $(LOCAL_PATH)/prebuilt-audio/libtinyalsa.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libtinyalsa.so

# Stock tinyxml2 in /odm (vendor namespace searches /odm/lib64 before /vendor/lib64;
# Xiaomi prebuilt audio libs are ABI-incompatible with the source-built one)
PRODUCT_COPY_FILES += $(LOCAL_PATH)/prebuilt-audio/libtinyxml2.so:$(TARGET_COPY_OUT_ODM)/lib64/libtinyxml2.so
# AGM IPC service: stock audio HAL waits for vendor.qti.hardware.AGMIPC@1.0::IAGM/default
# stock audio HAL hosts AGM in-process; an external service steals GSL init
# PRODUCT_PACKAGES += vendor.qti.hardware.AGMIPC@1.0-service
# AGM (stock libagm) reads ACDB files from /odm/etc/acdbdata/<variant>
PRODUCT_COPY_FILES += \
    vendor/xiaomi/sheng/proprietary/vendor/etc/acdbdata/kalama_mtp/Forte_acdb_cal.acdb:$(TARGET_COPY_OUT_ODM)/etc/acdbdata/Forte/Forte_acdb_cal.acdb \
    vendor/xiaomi/sheng/proprietary/vendor/etc/acdbdata/kalama_mtp/Forte_workspaceFileXml.qwsp:$(TARGET_COPY_OUT_ODM)/etc/acdbdata/Forte/Forte_workspaceFileXml.qwsp
