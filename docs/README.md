# Local bring-up notes (uwuAOSP 17.0, 2026-12-01)

These files are the working state of the sheng bring-up, pushed here because the
upstream branches do not contain them.

## What is in this repo that upstream does not have

| Path | Why |
| --- | --- |
| `prebuilt-display/` | Stock Xiaomi/Qualcomm display stack (composer service, SDM/gralloc libs, lights HAL, displayfeature services). **Without it the panel never turns on.** Moved here from `hardware/qcom-caf/sm8550/display/sheng-stock`; `device.mk` now references `$(LOCAL_PATH)/prebuilt-display/...`. |
| `prebuilt-audio/` | AOSPA audio HAL libs, including `libaudioroute.so` / `libtinyalsa.so` (the source-built ones crash on missing controls). |
| `configs/audio/odm/` | ODM mixer/resourcemanager overrides for the four-speaker stereo path. |
| `prebuilt-odm/lib64/libmiBrightness.so` | AOSPA-patched brightness library. **Copy it over `vendor/xiaomi/sheng/proprietary/odm/lib64/libmiBrightness.so` after running `extract-files.py`** — the stock one does not load on this build. It is not wired through `device.mk` because the vendor repo installs that path as a module. |
| `sepolicy/vendor/displayfeature.te`, `hal_light_xiaomi.te` | SELinux domains for the two services above. |
| `docs/local_manifests/` | The two local manifests needed to sync this tree: `01-sheng.xml` (uwuAOSP-TestDT forks, 5.15 kernel prebuilts, hardware/xiaomi) and `02-fix-tesseract.xml` (shallow tesseract, the upstream pack is corrupt). Copy both into `.repo/local_manifests/` before `repo sync`. |
| `docs/` | Root causes (BUGS.md), device status (DEVICE.md), release notes (RELEASE.md). |
| `tools/` | Build/flash/restore/upload helpers used during bring-up. They assume the workspace layout of `/home/tc191/Android` and the `uwuaosp/` source tree. |

## Syncing to this branch

`docs/local_manifests/01-sheng.xml` points at `uwuAOSP-TestDT` (the upstream
tree, without these fixes). After the first `repo sync`, switch the device
project to this branch:

```bash
git -C device/xiaomi/sheng remote add tc1911 git@github.com:tc1911/android_device_xiaomi_sheng.git
git -C device/xiaomi/sheng fetch tc1911 uwu-17.0
git -C device/xiaomi/sheng checkout -B uwu-17.0-local FETCH_HEAD
```

## Known state

- 5.15 kernel build is usable; OTA release `v17.0-20261201` was published and validated (sha256 `b162e65f...`).
- 6.18 kernel branch was abandoned: it never got past early kernel init, with no ramoops/pstore/last_kmsg output. The DTB used was the 5.15 stock one — if this is retried, the kernel and DTB must come from the same source.
- Remaining known issues: vibrator HAL crashes once at boot then restarts; Caps Lock LED is dropped by the 5.15 keyboard driver.
