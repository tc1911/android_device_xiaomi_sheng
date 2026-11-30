#!/bin/bash
cd /home/tc191/Android/uwuaosp
source /home/tc191/Android/android-env.sh
source build/envsetup.sh >/dev/null 2>&1
lunch uwu_sheng-cp2a-userdebug >/dev/null
uni -j 10 otapackage
