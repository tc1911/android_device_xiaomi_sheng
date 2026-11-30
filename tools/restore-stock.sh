#!/bin/bash
# Restore sheng to stock HyperOS fastboot ROM, then leave device bootable.
set -o pipefail
D="/home/tc191/下载/O-sheng-ota_images-v4.1.6-OS4.0.12.0.XNXCNXM-user-17.0"
IMG="$D/images"
OUT=/home/tc191/Android/refs/stock-super
mkdir -p "$OUT"

if [ ! -f "$OUT/super.img" ]; then
  echo "[*] decompress super.img.zst"
  zstd -d -f "$D/super.img.zst" -o "$OUT/super.img" || exit 1
fi
ls -l "$OUT/super.img" | awk '{print $5, $9}'

fastboot devices || exit 1

echo "[*] flash super"
fastboot flash super "$OUT/super.img" || exit 1

for p in abl aop aop_config bluetooth cpucp devcfg dsp dtbo featenabler hyp imagefv init_boot keymaster modem multiimgqti qupfw recovery shrm tz uefi uefisecapp vbmeta vbmeta_system vendor_boot xbl xbl_config xbl_ramdump; do
  echo "[*] flash ${p}_ab"
  fastboot flash "${p}_ab" "$IMG/${p}.img" || exit 1
done

echo "[*] flash boot_ab"
fastboot flash boot_ab "$IMG/boot_a.img" || exit 1

echo "[*] wipe data"
fastboot erase metadata || exit 1
fastboot flash metadata "$IMG/metadata.img" || exit 1
fastboot erase userdata || exit 1
fastboot erase frp || exit 1

fastboot set_active a || exit 1
fastboot reboot || exit 1
echo "[*] restore done, waiting for boot"
for i in $(seq 1 120); do
  b=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
  [ "$b" = "1" ] && echo "boot_completed=1" && break
  sleep 5
done
adb shell 'getprop ro.build.version.release; getprop ro.build.description' 2>&1 | head -3
echo RESTORE_STOCK_DONE
