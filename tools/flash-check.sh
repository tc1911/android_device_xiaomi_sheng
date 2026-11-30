#!/bin/bash
# 刷入 + 首启验证（sheng）
Z=/home/tc191/Android/uwuaosp/out/target/product/sheng/uwu_sheng-ota.zip
OUT=/home/tc191/Android/logs-flash.log
exec > >(tee "$OUT") 2>&1

echo "== pkg $(stat -c%s "$Z") bytes $(date)"
adb reboot sideload
for i in $(seq 1 60); do adb devices | grep -qw sideload && break; sleep 2; done
adb devices
adb sideload "$Z" | tail -2

echo "== waiting boot"
for i in $(seq 1 240); do
  st=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
  [ "$st" = "1" ] && break
  sleep 5
done
adb wait-for-device
echo "boot_completed=$(adb shell getprop sys.boot_completed | tr -d '\r') slot=$(adb shell getprop ro.boot.slot_suffix | tr -d '\r')"
echo "build=$(adb shell getprop ro.build.description | tr -d '\r')"
echo "kernel=$(adb shell uname -r | tr -d '\r')"
echo "kernel_ver=$(adb shell cat /proc/version | tr -d '\r' | cut -c1-90)"
echo "--- modules ---"
adb shell 'ls /vendor/lib/modules | wc -l; ls /vendor/lib/modules/modules.load | wc -l; ls /system/lib/modules 2>/dev/null | wc -l' 2>&1
echo "--- services ---"
adb shell 'echo sf=$(getprop init.svc.surfaceflinger); echo composer=$(getprop init.svc.vendor.qti.hardware.display.composer); echo bootanim=$(getprop init.svc.bootanim); echo audioserver=$(getprop init.svc.vendor.audio.service)' 2>&1
echo "--- display ---"
adb shell dumpsys SurfaceFlinger 2>/dev/null | grep -E "activeMode|isEnabled" | head -4
echo "--- sdm/composer errors ---"
timeout 25 adb logcat -d -b all 2>/dev/null | grep -cE "Prepare failed|SetUpCommit failed|BAD_DISPLAY|NOT_VALIDATED|failed to get hwcomposer|CANNOT LINK"
echo "--- crashes ---"
timeout 25 adb logcat -d -b crash 2>/dev/null | grep -E "FATAL|signal" | head -6
echo "--- keyboard/led ---"
adb shell dumpsys input 2>/dev/null | grep -A2 "Xiaomi Keyboard" | grep -E "Enabled|KeyboardType" | head -4
adb exec-out screencap -p > /home/tc191/Android/shot-618.png 2>/dev/null; echo "shot=$(stat -c%s /home/tc191/Android/shot-618.png)"
echo "== done $(date)"
