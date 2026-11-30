# uwuAOSP 17.0 — 小米平板 6S Pro (sheng) 5.15 内核版

- 构建：`uwu_sheng-userdebug 17 CP2A.260605.016 eng.tc191 test-keys`
- 包名：`uwu_sheng-17.0-20261201-OTA.zip`
- 大小：3,271,732,252 字节
- sha256：`b162e65f371ea712f0a7adaada663cd9812099b51fea55be545733b08a2fa7e1`
- 内核：原厂 `5.15.178-android13-8-00021-g6f2f96be86b9-ab13729987`
- 基线固件：HyperOS `OS4.0.12.0.XNXCNXM`（sheng）

## 下载

Release 里是 7 个分卷，每个 ≤ 500 MiB（GitHub 单文件上限 2 GiB，且大文件直传在中国网络下容易断）：

| 文件 | 大小 | sha256 |
| --- | --- | --- |
| `uwu_sheng-17.0-20261201-OTA-chunk.z01` | 524,288,000 | `3a64ad5d51a54aab4784982525b46ab5f6bd1a2c093a85b08d626b4b024eff39` |
| `uwu_sheng-17.0-20261201-OTA-chunk.z02` | 524,288,000 | `571217faad6daf1b1c31eb5db0c2e757003496860b58dacd9ae39bda61635055` |
| `uwu_sheng-17.0-20261201-OTA-chunk.z03` | 524,288,000 | `0e4abd2c8ec293f851c00104e07eeb4dd6c3ad3d64d99daa72dded5b346642f3` |
| `uwu_sheng-17.0-20261201-OTA-chunk.z04` | 524,288,000 | `27817962a5eeaf413b1205c772e2e0fb64a5b01ef003c645aac954a2c17c5aae` |
| `uwu_sheng-17.0-20261201-OTA-chunk.z05` | 524,288,000 | `4849273f01384b87bbf41e8f742da4560a593575e97ed8290ee23ec89108db9b` |
| `uwu_sheng-17.0-20261201-OTA-chunk.z06` | 524,288,000 | `faeb9a2aa9b545aa331083424ee691e1cf6050e3f069ea181d951a2e9c5c206f` |
| `uwu_sheng-17.0-20261201-OTA-chunk.zip` | 126,004,468 | `b6342bcda8895f9d345336436757d24b018bdcee0a3ea217c1e586ab489e9e9a` |

合并/解出（7 个文件放同一目录，用 7-Zip；Windows 也可直接右键用 7-Zip 打开 `.zip` 解压）：

```bash
7z x uwu_sheng-17.0-20261201-OTA-chunk.zip     # 得到 uwu_sheng-17.0-20261201-OTA.zip
sha256sum uwu_sheng-17.0-20261201-OTA.zip      # 应为 b162e65f...
```

注意：Info-ZIP 3.0 的 `zip -s 0 ... --out ...` 在这个分卷上会截断（已验证输出只有 2 卷大小），不要用。

## 刷入

需要已解锁 bootloader、能进系统的 HyperOS。

```bash
adb reboot sideload          # 等到 adb devices 显示 sideload
adb sideload uwu_sheng-17.0-20261201-OTA.zip
```

刷完会切到另一个槽启动。首次开机 dexopt 较久（几分钟），属正常现象。

## 已验证可用

- 显示：开机动画、首屏、桌面、144 Hz 档位、熄屏/亮屏
- 音频：四扬声器双声道
- 输入：触摸、官方键盘（含触控板）
- 振动、Wi-Fi、蓝牙、充电等基础功能

## 已知问题

- 振动 HAL 开机会崩一次，init 自动重启后正常，不影响使用（P2）
- Caps Lock 指示灯不亮（EV_LED 能写入但驱动不转发，P3）
- 6.18 内核实验分支启动失败（内核早期即重启，无日志），**未包含在本包内**

## 回原厂

用官方 fastboot 全量包（`OS4.0.12.0.XNXCNXM`）按小米刷机脚本刷回，会清数据。

## 致谢

uwuAOSP / UwUniverse、设备树维护者 bk233 与 35 位贡献者、AOSPA（显示栈与 patchelf 库）、LineageOS（compat/sepolicy）、Qualcomm CAF、Xiaomi（内核与 blobs）、KernelSU、AOSP。
