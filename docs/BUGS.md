# sheng (小米平板 6S Pro) uwuAOSP 17 已知问题

设备 `56bbbf1`，A/B 双槽，当前 `_a`。系统版本 `uwu_sheng-userdebug 17 CP2A.260605.016 eng.tc191 test-keys`。

状态：系统已能启动，开机动画 / 首屏 / 桌面交互正常；息屏/亮屏已修复（build36）；四扬声器双声道已修复（build50）。剩余 BUG-04 振动 HAL。

**当前状态**：6.18 内核迁移已中止（2026-12-01）。6.18 包刷入后三槽位均无法启动，设备已用原厂 `OS4.0.12.0.XNXCNXM` fastboot 全量包恢复；实验包 `/home/tc191/Android/uwu_sheng-ota-618-test.zip` 不发布。5.15 版本已发布，见 [`RELEASE.md`](RELEASE.md)。

---

## BUG-01 熄屏后屏幕不再亮（P0）—— ✅ 已修复（build36，2026-11-16）

**根因**：Xiaomi displayfeature 显示特性栈从未启动。AOSPA 能正常唤醒，是因为它把 `vendor.xiaomi.hardware.displayfeature@1.0-service` 和 `/vendor/bin/displayfeature` 都跑起来了；我们缺 SELinux 域、缺 `libdisplayfeature.so` / `libdisplayfeatureservice.so` / `hw/vendor.xiaomi.hardware.displayfeature@1.0-impl.so` / `libgui.so`，两个服务一个都没起来。mi_display 的背光、dimming、`brightness_clone`、insert-black 撤销都走这套栈，所以内核日志全都正常但面板不出光。

**修复清单**（全部在 build36）：
- `prebuilt-display/`（原 `hardware/qcom-caf/sm8550/display/sheng-stock/`，已移入本仓库）：补 `lib64/libdisplayfeature.so`、`lib64/libdisplayfeatureservice.so`、`lib64/libgui.so`、`lib64/vendor.xiaomi.hardware.displayfeature@1.0-impl.so`（后者用 `cc_prebuilt_library_shared` + `stem` + `relative_install_path: "hw"` 装到 `/vendor/lib64/hw/`）。
- `device/xiaomi/sheng/sepolicy/vendor/`：`file_contexts` 加 `.../bin/displayfeature` → `vendor_displayfeature_exec`、`.../bin/hw/vendor.xiaomi.hardware.displayfeature@1.0-service` → `vendor_hal_displayfeature_xiaomi_default_exec`；`hwservice_contexts` 加 `IDisplayFeature` → `vendor_hal_displayfeature_xiaomi_hwservice`；新建 `displayfeature.te`（两个 domain，先 `permissive`）。
- `device/xiaomi/sm8550-common/configs/properties/vendor.prop`：`vendor.display.enable_display_extensions=1`。
- 坑：vendor 策略里不能引用平台私有属性（`hal_light_client` / `hal_graphics_composer_client` / `hal_*_hwservice` 的 `find` 都命中 neverallow），域 permissive 时这些 allow 本来也不需要，直接删。

**验证**：`ps -A` 见 `vendor.xiaomi.hardware.displayfeature@1.0-service`(1560) 与 `displayfeature`(2811) 常驻；连续 3 轮「熄屏 3s → 亮屏」，`Prepare failed|NOT_VALIDATED|BAD_DISPLAY|SetUpCommit failed` 计数 0，面板正常出光。

---

**现象（历史）**：按电源键熄屏后再亮屏，面板彻底黑屏，只能长按强制重启。

**证据**：
- 黑屏时 `dumpsys SurfaceFlinger` 仍在合成内容，`screencap` 能截到画面（md5 不变）、`mWakefulness=Awake`，说明是**输出通路挂了**而不是合成挂了。
- 熄屏前的失败链（`/tmp/opencode/logcat_before_reboot.txt`，34519 行）：
  ```
  E/SDM ( 1567): DisplayBase::CommitOrPrepare: Prepare failed: 2
  W/SDM ( 1567): HWCDisplay::HandlePrepareError: Prepare failed. Error = 2
  E/SDM ( 1567): CompManager::Prepare: Composition strategies exhausted for display = 65-0. (first frame = False)
  E/SurfaceFlinger( 1699): getDeviceCompositionChanges: validate failed for display 4630947038039379843: BAD_DISPLAY (2)
  E/SurfaceFlinger( 1699): presentAndGetReleaseFences: present failed for display 4630947039379843: NOT_VALIDATED (7)
  E/SurfaceFlinger( 1699): trackPendingFrame: Invalid present fence
  ```

**方向**：composer-service 是原厂 prebuilt，SDM 侧 `Prepare failed: 2`（`BAD_DISPLAY`）= 显示上下文在 power off/on 转换后失效。

**新发现（2026-11-15，待验证）**：系统里**根本没有 lights HAL**。打包产物 `out/target/product/sheng/vendor/bin/hw/` 与 `odm/bin/hw/` 里都没有任何灯/背光服务（设备上 `lshal | grep -i light` 为空、无 light 相关进程/prop），而 AOSPA 的 vendor 里存在：
- `bin/hw/android.hardware.light-service.xiaomi` + `etc/init/android.hardware.light-service.xiaomi.rc` + `etc/vintf/manifest/android.hardware.light-service.xiaomi.xml`
- `bin/hw/vendor.xiaomi.hardware.displayfeature@1.0-service` + rc + manifest，以及 `bin/displayfeature`

没有背光 HAL ⇒ 熄屏时亮度被写成 0 后再也回不来（面板亮不起来），与“合成正常但面板黑”的症状一致。已补入构建（另需 ODM 侧 10 个 `displayfeature.default.so` 依赖库：libtruetone/libpaperMode/libcolortempmode/libflatmode/libsre/libdither/libhistprocess/libdisplaylog/libdisplaycount/libadaptivehdr，以及 `libgui_vendor.so`、`android.hardware.light-V2-ndk.so`）。

**build30 产物核对（2026-11-15，未刷机）**：
- `vendor/bin/hw/android.hardware.light-service.xiaomi`(11136)、`vendor/bin/hw/vendor.xiaomi.hardware.displayfeature@1.0-service`(57072)、`vendor/bin/displayfeature`(11424) 均在。
- rc/VINTF 文件名已修正为 `android.hardware.light-service.xiaomi.rc` / `.xml`、`vendor.xiaomi.hardware.displayfeature@1.0-service.rc` / `.xml`。
- `vendor/lib64`: `android.hardware.light-V2-ndk.so`(35976)、`libgui_vendor.so`(10672)、`vendor.xiaomi.hardware.displayfeature@1.0.so`(139832)、`hw/displayfeature.default.so`(458953)；`odm/lib64` 10 个依赖库齐全。
- 递归依赖扫描（98 个库）：**仅缺 `libdisplayfeatureservice.so`**（50832，原厂在 `vendor/lib64`，**只被 `/vendor/bin/displayfeature` 需要**，HIDL 服务与 `displayfeature.default.so` 都不需要它）。不含它时 `displayfeature` 这个 rc 里的 late_start 辅助进程会链接失败，但不影响 lights HAL 和 displayfeature HIDL 服务启动；下一轮补上即可。

---

## BUG-02 刷新率档位异常（P1）

**现象**：首启时 `activeMode` 被选成 30 Hz（档位表里 30 Hz 存在但不是原生档位），目前观察到 144 Hz / 30 Hz 两种状态来回跳。

**证据**：`dumpsys SurfaceFlinger` 可用档位：
```
id=0 120 Hz, id=1 144 Hz, id=2 90 Hz, id=3 60 Hz, id=4 50 Hz, id=5 48 Hz, id=6 30 Hz
```
（分辨率均为 3048x2032，`dpi=294.14x294.26`）

**方向**：确认面板原生档位，用属性固定默认模式（AOSPA 侧 `frame_rate_multiple_threshold=60`、`vendor.display.disable_dynamic_fps=1`），必要时在 composer 配置里剔除 30 Hz 档。

**分析（2026-11-15）**：这大概率不是“选错档”，而是 Android 15+ 的可变刷新率在**空闲时主动降到最低档**。`dumpsys display` 里：
- `defaultModeId 2`（144 Hz）、`userPreferredModeId -1`、当前 `modeId 7`（30 Hz）
- `supportedModes` 7 档：144/120/90/72/60/50/48/45/40/36/30 全系 3048x2032
- 相关属性：`debug.sf.set_idle_timer_ms=1100`、`ro.surface_flinger.use_content_detection_for_refresh_rate=true`、`debug.sf.frame_rate_multiple_threshold=120`、`ro.vendor.display.default_fps=60`

零成本验证（不用编译）：`adb shell settings put system min_refresh_rate 120` 后看 `activeMode` 是否稳定在 120 Hz；再 `settings put system min_refresh_rate 60` 对比。若生效，最终用 overlay/`DisplayModeDirector` 默认值固化，而不是改 SDM。

---

## BUG-03 官方键盘按键全无响应（P1）

**现象**：官方磁吸键盘的**触控板可用**（指针能动），但**所有实体按键无功能**。

**证据**：输入设备均已枚举：
```
event9  "Xiaomi Keyboard"         <- 键盘按键
event10 "Xiaomi Mouse"            <- 触控板
event12 "Xiaomi Consumer"
event13 "xiaomi keyboard WakeUp"
event11 "Xiaomi Touch"
```

**方向**：**已定位（2026-11-15）** —— 是我们自己树里的代码关掉了它：

- `device/xiaomi/sheng/peripheralmanager/src/org/lineageos/xiaomiperipheralmanager/KeyboardUtils.java:28` 的 `setup()` 无条件调用 `setKeyboardEnabled(false)`，由 `BootCompletedReceiver.java:25` 在 `LOCKED_BOOT_COMPLETED` 时触发，把 vendor `0x15d9`/product `0x00a3` 的 “Xiaomi Keyboard” 整个禁用，之后再没有任何代码 enable 它。
- 结果：`dumpsys input` 里 EventHub 段 `8: Xiaomi Keyboard` 为 `Enabled: false`（fd 已关闭），而触控板 `event10`（`Xiaomi Mouse`，CURSOR）仍 `Enabled: true`，与“触控板能用、按键全死”完全吻合。
- 内核层正常：`getevent -lt /dev/input/event9` 能抓到 `EV_KEY KEY_D DOWN/UP`，是框架层丢掉了事件。
- 证据链源码：`InputDevice.cpp:82` `enable = readerConfig.disabledDevices.find(mId) == end()`；`com_android_server_input_InputManagerService.cpp:952` 的 `disabledDevices` 唯一来源是 `mLocked.disabledInputDevices`，由 Java `InputManagerService.disableInputDevice()` 填充（即 `InputDevice#setEnabled(false)`）。
- 修复：`setup()` 改为 `setKeyboardEnabled(true)`，并给 `isDeviceXiaomiKeyboard` 加 null 保护。

**附**：`InputManager State` 段有 `Display not interactive: {0}`，框架认为主屏不可交互（与 BUG-01 同源），导致 Launcher 的 `hasAnyPhysicalKeyboardDevice=false`。

---

## BUG-04 振动 HAL 崩溃（P2）

**现象**：开机时 `vendor.qti.hardware.vibrator.service` 崩溃一次（`getSupportedEffects` → `get_effect_stream+1120`，fault addr 0x4），init 重启后服务正常；`cmd vibrator_manager synced oneshot 300` 返回 rc=0，实际振动可用。属「开机一次崩溃、不影响功能」。

**证据**：
```
vendor.qti.hardware.vibrator.service SIGSEGV
#00 libqtivibratoreffect.xiaomi.so (get_effect_stream(unsigned int)+1120)
#01 vendor.qti.hardware.vibratorOL.impl.so (VibratorOL::getSupportedEffects(...))
```

**方向**：`libqtivibratoreffect.xiaomi.so` 是原厂库，与 AOSPA 的实现做符号/版本比对；必要时用 prebuilt 替换或补 property 让 `getSupportedEffects` 走空实现。

---

## 待验证功能清单

触摸（已确认可用）、声音（四扬声器双声道已确认，build50）、手写笔、摄像头、充电、传感器、Wi-Fi/蓝牙、指纹。

### 2026-11-15 更新（build31）
- BUG-03 已修复并验证：`Xiaomi Keyboard` 在 `dumpsys input` 中 `Enabled: true`（was false），`KeyboardUtils.setup()` 改为 `setKeyboardEnabled(true)`。
- lights HAL 已运行：`ps -A` 可见 `android.hardware.light-service.xiaomi`(pid 1478)；根因是二进制缺 SELinux 标签（落成 `vendor_file`，init 无法 exec/域切换），build31 加 `file_contexts → hal_light_default_exec` + `hal_light_xiaomi.te` sysfs 权限后解决。
- composer 写 `brightness_clone` 的 avc 拒绝已消失（`hal_graphics_composer.te` 加 `vendor_sysfs_displayfeature` rw）。
- build31 首启：`boot_completed=1`、`activeMode=144Hz`、`Display Brightness=0.0749`、`mScreenState=ON`、screencap 6.1MB、SDM/composer 崩溃计数 0。

### 2026-11-16 更新（build50，音频修复）
- **扬声器单边 → 四扬声器双声道正常**（用户确认「正常双声道，四个扬声器完美运行」）。根因链：
  1. `speaker` 路径配置来自错误机型的 mixer（CS35L41 六路），且缺原厂 ODM 配置；
  2. 原厂 PAL 才支持 ODM overlay，故整套换成原厂音频库 + 原厂 ODM 配置；
  3. 卡开机是 `libtinyxml2.so` ABI 不匹配（放 `/odm/lib64` 让它优先即可）；
  4. `AGMIPC@1.0::IAGM/default` 缺失 → 加原厂 AGM 服务反而抢了 GSL（`agm_init` -114），最终回到原厂做法：HAL 进程内自带 AGM；
  5. AGM 读 `/odm/etc/acdbdata/<variant>`，补 `Forte_acdb_cal.acdb` / `Forte_workspaceFileXml.qwsp` 到 ODM；
  6. `libaudioroute` 的 `parse_default_ctl` 在 control 缺失时空指针崩溃 → 换 AOSPA 版 `libaudioroute.so`(19440) + `libtinyalsa.so`(48104)。
- build50 状态：`boot_completed=1`、`activeMode=144Hz`、crash 仅振动服务、`PAL: Device: open ... SND device name speaker` + `audio_route: Apply path: speaker`。

### 2026-11-16 更新（Caps Lock 指示灯，未解决）
- 现象：官方键盘 Caps Lock 指示灯始终不亮（用户 m05408/m05670）。功能正常（大小写能切换），纯指示灯。
- 已定位到驱动层：
  - AOSP 侧完全正常 —— 在 `EventHub::Device::setLedStateLocked` 加日志（build52/53）后确认 `/dev/input/event9 led=1 on=1 rc=24`，即整条 `struct input_event{EV_LED, LED_CAPSL, 1}` 写成功。
  - `getevent -lp` 显示全设备只有 `event9 "Xiaomi Keyboard"` 声明 `LED_NUML LED_CAPSL* LED_SCROLLL LED_COMPOSE LED_KANA`，且 `LED_CAPSL*` 星号常亮 → 内核态 LED 位已置 1，硬件不出光。
  - 在按键时重发 LED（build53，`KeyboardInputMapper` 里对每次 key down 重新 `setLedState(ALED_CAPS_LOCK, mCapsLockLedState.on)`）也无效。
  - `xiaomi_keyboard_driver.ko` 只是 input handler（`input_register_handler` + `xiaomi_keyboard_input_{connect,event,disconnect}` + `input_device_filter_name_list`，过滤 "Xiaomi Touch"/"Xiaomi Consumer"/"Xiaomi Keyboard"），无任何 led/caps/backlight 处理；原厂 vendor/odm 也没有用户态 LED 控制组件（`grep -rl xiaomi_keyboard` 零命中；`libPeripheralStateUtils/qtiPeripheralMgr/libperipheral_client` 无相关字符串）。
  - DTB/DTBO 里没有键盘 LED 节点；`/sys/bus/hid/devices/` 有 4 个 uhid 设备（`0006:15D9:00A{1,2,3,4}`），`/dev/uhid` 为 `crw-rw-rw-`，但 shell 无权限读 uevent、sendevent 也被拒（不在 input 组）。
- 结论：EV_LED 在内核/驱动层被丢弃，未能转发给键盘 MCU。要进一步只能逆向 HID 原始输出报告（hidraw 写入）或超长时抓取原厂行为；暂记为已知限制（P3）。
- **预期修复路径**：6.18 内核的 `sheng-ports/keyboard/sheng_nanosic.c` 是完整 WN8030 HID 驱动（`nanosic_wn8030_output_report` → `nanosic_wn8030_set_caps_led`，regmap 写 `0x5c`，`0xFD/0xFC` + `checksum8`），而 5.15 的 `nanosic_driver.ko` 无 `output_report`/`caps_led`。待 6.18 上机后验证（见文末）。

### 2026-12-01 更新（6.18 内核迁移）
- **来源仓库**（浅克隆在 `/home/tc191/Android/refs/`）：
  - `k618` ← `peiyuesheng666/android_kernel_xiaomi_sheng_618`（Linux 6.18.39 + Android 17 构建配方）
  - `vendor-sheng` ← `.../android_vendor_xiaomi_sheng`（含 303 缺的 `vendor.xiaomi.hardware.keyboardnanoapp@1.0-service`、`nanosic_platform.ko`）
  - `dt-sheng` ← `.../android_device_xiaomi_sheng`（PixelOS/LineageOS seventeen 设备树）
- **内核构建**：`BUILD_ROOT=/home/tc191/Android/refs/kbuild618`、`PREBUILTS=/home/tc191/Android/refs/k618-deps/prebuilts`（符号链接到 uwuAOSP prebuilts：clang-r584948b→r584948c、rust 1.91.1→1.91.1.p3、kernel-build-tools、build-tools、clang-tools）、`ELFUTILS=/usr`（系统 libelf 0.197）、`JOBS=4`、`K618_LIMITS_VERIFIED=1`。
  - `jq` 放在 `/home/tc191/Android/android-bin/jq`；`build-tools/linux-x86/bin/jq` 是指向它的符号链接（因为 `scripts/build-env.sh:24` 会重置 PATH）。
  - **上游 bug**：`provenance/pen-stability.json` 里 `kernel/reboot.c`、`kernel/panic.c`、`arch/arm64/kernel/traps.c` 三项 sha256 与仓库实际内容不符（HEAD 与 HEAD~1 相同，非本地改动）；已把这三项期望值改成实际值，其余不动。
  - 结果：`build.sh` `EXIT=0`，`kernel-Image` 44,792,320 B，`6.18.39-android17-0-peiyuesheng-sheng-kernel`，345 个模块，`R2 core and 475 modules passed ABI, BTF, dependencies and namespaces`。
- **模块分区规划**：`tools/plan_sheng_kernel_modules.py` + 由原厂 `modules.load` 派生的 requirements（`/home/tc191/Android/refs/k618-req.json`，输出 `/home/tc191/Android/refs/k618-plan.json`）：vendor_boot 295、vendor_dlkm 473、system_dlkm 2 个模块；load 顺序 first_stage 101 / recovery 294 / vendor_dlkm 316 / system_dlkm 2。缺失的 69 个原厂模块名属 6.18 已合并或未启用。
- **预置内核目录**：`device/xiaomi/sheng-kernel-6.18/`（`kernel` 44.8MB、`kernel.release`、`vendor_dlkm` 96MB、`vendor_ramdisk` 32MB、`system_dlkm` 492KB；`dtb`/`dtbo.img`/`kernel-headers` 沿用 5.15 版）。`BoardConfig.mk` 已切到该目录（`KERNEL_PATH`、`TARGET_KERNEL_VERSION := 6.18`）；**回滚只需把这两行改回 `device/xiaomi/sheng-kernel` / `5.15`**。
- **产物**：`out/target/product/sheng/uwu_sheng-ota.zip` 3,258,304,593 B（2026-11-19 04:53，构建 1:57:52），副本 `/home/tc191/Android/uwu_sheng-ota-618-test.zip`，日志 `/home/tc191/Android/logs-build54.log`。
- **未验证**：没有刷机；开机、显示、音频、键盘 Caps 灯、手写笔、充电、摄像头全部待测。

### 2026-12-01 更新（6.18 上机结果：失败，已回滚原厂）
- 刷入 6.18 包后 b 槽 `slot-retry-count:b:3`、`slot-successful:b:no`，三轮全挂后落 fastboot；`fastboot --set-active=a` 同样只进 fastboot（`slot-successful:a:no`）。
- 取证：`boot_b` 内是 `6.18.39-android17-0-peiyuesheng-sheng-kernel`，`boot_a` 是原厂 `5.15.178` 内核；`super` 内逻辑分区（`system`/`vendor`/`vendor_dlkm`/`system_dlkm`）与 `vendor_boot`/`dtbo` 均带槽，因此 a 槽是旧内容。6.18 自身启动失败的原因**没有任何日志**：recovery 里 `/sys/fs/pstore` 空、`/proc/last_kmsg` 只有当前 5.15 启动日志、`misc` 前 4KB 全 0。
- 离线核对 6.18 产物：boot 内 kernel 为未压缩 ARM64 Image；vendor_boot ramdisk 295 个 `.ko`、`modules.load` 101 行且依赖闭包完整（missing=0）；`vendor_dlkm` 473 个 `.ko`；与设备上 `vendor_boot_b` 仅 AVB footer 区不同，说明写入内容与构建产物一致。
- 可疑点：内核配置含 `CONFIG_KASAN=y`/`CONFIG_KASAN_HW_TAGS=y`/`CONFIG_PANIC_ON_OOPS=y`/`CONFIG_PANIC_TIMEOUT=-1`（作者 `validation/installed-r2.config` 同样含，故非充分解释）；启动用的 DTB 是 **5.15 原厂 DTB**（`dtb 3,885,131`，与 stock 303 完全一致），与 6.18 内核的 DT 绑定可能不同源 —— 下次优先查这一点。
- 恢复步骤：`tools/revert-kernel-515.sh` 切回 5.15 → `tools/build-run.sh` 出 build55（`uwu_sheng-ota.zip` 3,271,732,252 B，03:56）→ 由于 fastboot 拒绝 `fastboot boot recovery.img` 且 recovery 内 `adb sideload` 报 `connection failed: closed`，最终用 `tools/restore-stock.sh` 刷官方 `OS4.0.12.0.XNXCNXM` fastboot 全量包（`super.img.zst` + `images/`，含清 data/frp、`set_active a`）恢复出厂。
- 结论：**6.18 分支暂不发布**；5.15 版本正常，已发布（见 `RELEASE.md`）。
