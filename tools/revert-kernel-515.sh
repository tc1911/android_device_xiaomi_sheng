#!/bin/bash
set -e
f=/home/tc191/Android/uwuaosp/device/xiaomi/sheng/BoardConfig.mk
sed -i 's#^KERNEL_PATH := device/xiaomi/sheng-kernel-6.18$#KERNEL_PATH := device/xiaomi/sheng-kernel#' "$f"
sed -i 's#^TARGET_KERNEL_VERSION := 6.18$#TARGET_KERNEL_VERSION := 5.15#' "$f"
grep -nE "^KERNEL_PATH :=|^TARGET_KERNEL_VERSION :=" "$f"
