#  Device Tree for Xiaomi Pad 6s Pro (sheng)

## Spec Sheet

| Feature                 | Specification                                                              |
| :---------------------- | :--------------------------------                                          |
| CPU                     | Octa-core (1x3.2 GHz Cortex-X3 & 2x2.8 GHz Cortex-A715 & 2x2.8 GHz Cortex-A710 & 3x2.0 GHz Cortex-A510)|
| Chipset                 | Qualcomm SM8550-AB Snapdragon 8 Gen 2 (4 nm)                                      |
| GPU                     | Adreno 740                                                                 |
| Memory                  | 8 GB / 12 GB / 16 GB                                                               |
| Shipped Software        | Android 14, up to 3 major OS updates, HyperOS                                                       |
| Storage                 | 256 GB / 512 GB / 1 TB                                                           |
| Battery                 | 10000 mAh                                                                   |
| Dimensions              | 278.7 x 191.6 x 6.3 mm (10.97 x 7.54 x 0.25 in)                              |
| Display                 | 12.4 inches, 457.8 cm2 (~85.7% screen-to-body ratio)                       |
| Rear Camera             | 50 MP, f/1.8, (wide), 1/2.76", 0.64µm, PDAF / Auxiliary lens                            |
| Front Camera            | 32 MP, f/2.2, (wide), 1/3.6", 0.61µm                                   |
| Release Date            | February 2024                                                               |

## Device Picture

![pad6sp](https://i02.appmifile.com/966_operator_sg/17/02/2024/d93754f43f5152e5d94407606f78d8ba.png)

## Bring-up status (uwuAOSP 17.0, 2026-12-01)

Display, four-speaker stereo audio, keyboard/touchpad, Wi-Fi, Bluetooth and
charging work on the 5.15 stock kernel. Remaining issues and full root-cause
notes are in [`docs/BUGS.md`](docs/BUGS.md); the build layout of the local
changes is described in [`docs/README.md`](docs/README.md).

Published OTA: <https://github.com/tc1911/android_device_xiaomi_sheng/releases/tag/v17.0-20261201>.
The 6.18 kernel branch is abandoned (early kernel reset, no logs).
