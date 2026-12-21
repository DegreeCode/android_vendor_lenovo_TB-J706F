ifeq ($(strip $(TB_J706F_VENDOR_PROFILE)),android11-row)
j706f_vendor_root := $(call my-dir)/proprietary/android11-row
else ifeq ($(strip $(TB_J706F_VENDOR_PROFILE)),android12-zui)
j706f_vendor_root := $(call my-dir)/proprietary/android12-zui
else
$(error Set TB_J706F_VENDOR_PROFILE to android11-row or android12-zui before inheriting TB-J706F-vendor.mk)
endif

# Stock userspace libraries remain local until their dependencies are validated.
j706f_firmware := \
    firmware/ath10k/WCN3990/hw1.0/board.bin \
    firmware/qca/crbtfw11.tlv \
    firmware/qca/crbtfw20.tlv \
    firmware/qca/crbtfw21.tlv \
    firmware/qca/crnv11.bin \
    firmware/qca/crnv20.bin \
    firmware/qca/crnv21.bin \
    firmware/qcom/a618_gmu.bin \
    firmware/qcom/a630_sqe.fw \
    firmware/qcom/sm7150/lenovo/tb-j706f/a615_zap.b00 \
    firmware/qcom/sm7150/lenovo/tb-j706f/a615_zap.b01 \
    firmware/qcom/sm7150/lenovo/tb-j706f/a615_zap.b02 \
    firmware/qcom/sm7150/lenovo/tb-j706f/a615_zap.mdt \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b00 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b01 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b02 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b03 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b04 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b05 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b06 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b07 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b08 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b09 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b10 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b11 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b12 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b13 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b14 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b15 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b16 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b17 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b18 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b19 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b20 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b21 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b22 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b23 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b24 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b25 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.b26 \
    firmware/qcom/sm7150/lenovo/tb-j706f/adsp.mdt \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b00 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b01 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b02 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b03 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b04 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b05 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b06 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b08 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b09 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.b11 \
    firmware/qcom/sm7150/lenovo/tb-j706f/cdsp.mdt \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b00 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b01 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b02 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b03 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b04 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b05 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b06 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b07 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b08 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b09 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b10 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b11 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b12 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b13 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b15 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b16 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b17 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b18 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b20 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b21 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b22 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b23 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b24 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b25 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.b26 \
    firmware/qcom/sm7150/lenovo/tb-j706f/modem.mdt \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.b00 \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.b01 \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.b02 \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.b03 \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.b04 \
    firmware/qcom/sm7150/lenovo/tb-j706f/venus.mdt

PRODUCT_COPY_FILES += $(foreach file,$(j706f_firmware),\
    $(j706f_vendor_root)/$(file):$(TARGET_COPY_OUT_VENDOR)/$(file))
