# sheng — 小米平板 6S Pro（uwuAOSP 17.0）

设备 `56bbbf1`，A/B 双槽，当前 `_a`。系统 `uwu_sheng-userdebug 17 CP2A.260605.016 eng.tc191 test-keys`。

## 当前状态（2026-12-01）

- 系统可启动：开机动画、首屏、桌面交互正常。
- 已修复：息屏/亮屏（build36，需 displayfeature 栈）、四扬声器双声道（build50）、键盘按键（build31 起）。
- 已知未解：振动 HAL 开机崩一次（不影响功能，P2）、Caps Lock 指示灯（P3）。
- **6.18 内核分支失败**：包能刷入但内核早期重启，两个槽都起不来，已用原厂 `OS4.0.12.0.XNXCNXM` 全量包恢复。实验包保留在 `/home/tc191/Android/uwu_sheng-ota-618-test.zip`，**不要发布**。
- **已发布 5.15 版**：`uwu_sheng-17.0-20261201-OTA.zip`（sha256 `b162e65f…`），Release 见 [`RELEASE.md`](RELEASE.md)，下载 <https://github.com/tc1911/android_device_xiaomi_sheng/releases/tag/v17.0-20261201>。

详见 [`BUGS.md`](BUGS.md)。

## 关键路径

| 内容 | 路径 |
| --- | --- |
| 源码树 | `/home/tc191/Android/uwuaosp` |
| 产物 | `uwuaosp/out/target/product/sheng/` |
| 5.15 内核预置 | `device/xiaomi/sheng-kernel/` |
| 6.18 内核预置 | `device/xiaomi/sheng-kernel-6.18/` |
| 6.18 内核源码/构建 | `/home/tc191/Android/refs/k618`、`refs/kbuild618` |
| 出包脚本 | `/home/tc191/Android/tools/build-run.sh` |

## 出包

```bash
/home/tc191/Android/tools/build-run.sh > /home/tc191/Android/logs-build.log 2>&1
```

`uni -j 10 otapackage`（12 核留 2 核）。增量约 12 分钟，全量约 2 小时。

## 刷机

```bash
adb reboot sideload
# 等 adb devices 显示 sideload
adb sideload uwuaosp/out/target/product/sheng/uwu_sheng-ota.zip
```

`vendor_dlkm`/`system_dlkm` 是超级分区里的逻辑分区，只能走 OTA sideload，不能 fastboot 单刷。
`boot_a` 回滚：`fastboot flash boot_a uwuaosp/out/target/product/sheng/boot.img`。

## 内核切换（6.18 ↔ 5.15）

`device/xiaomi/sheng/BoardConfig.mk`：

- 6.18：`KERNEL_PATH := device/xiaomi/sheng-kernel-6.18`、`TARGET_KERNEL_VERSION := 6.18`
- 5.15：`KERNEL_PATH := device/xiaomi/sheng-kernel`、`TARGET_KERNEL_VERSION := 5.15`

一键回滚：`/home/tc191/Android/tools/revert-kernel-515.sh`。

## 6.18 内核构建

```bash
cd /home/tc191/Android/refs/k618
export BUILD_ROOT=/home/tc191/Android/refs/kbuild618 \
       PREBUILTS=/home/tc191/Android/refs/k618-deps/prebuilts \
       ELFUTILS=/usr PYTHON=python3.11 JOBS=4 K618_LIMITS_VERIFIED=1
bash build.sh          # prepare → Image → modules → verify
```

模块分区用 `android/device/xiaomi/sheng/tools/plan_sheng_kernel_modules.py`，
requirements 由原厂 `modules.load` 派生（`refs/k618-req.json` → `refs/k618-plan.json`）。
预置目录的组装脚本：`refs/` 下 `assemble618.py`（记录在 BUGS.md）。

## 双系统启动（kShim）

项目在 `/home/tc191/项目/kShimC4sheng/`。基于 uwu 5.15 内核的镜像 `out/boot_a_kshim_uwu.img`（96,296,960 B，sha256 `daf2659b…`）已验证可进 Debian。
**不要用 0.0.6 原镜像**（base kernel 为 HyperOS 5.15.178，与 uwu 的 5.15.216 模块不匹配，会卡 fastboot）。
