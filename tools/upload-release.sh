#!/bin/bash
# Upload sheng OTA chunks to the GitHub release, skipping ones already present.
cd /home/tc191/Android || exit 1
R=tc1911/android_device_xiaomi_sheng
TAG=v17.0-20261201

uploaded=$(gh release view "$TAG" --repo "$R" --json assets --jq '.assets[].name')
for f in uwu_sheng-17.0-20261201-OTA-chunk.* uwu_sheng-17.0-20261201-OTA.sha256; do
  name=$(basename "$f")
  if echo "$uploaded" | grep -qx "$name"; then
    # re-upload sha256 every run so it tracks current hashes
    [ "$name" = "uwu_sheng-17.0-20261201-OTA.sha256" ] || { echo "[skip] $name"; continue; }
  fi
  ok=0
  for t in 1 2 3 4 5 6; do
    echo "[$(date +%H:%M:%S)] $name try $t"
    if timeout 900 gh release upload "$TAG" "$f" --repo "$R" --clobber; then ok=1; break; fi
    echo "[$(date +%H:%M:%S)] $name try $t failed/hung"
    sleep 10
  done
  [ $ok = 1 ] || echo "[FAIL] $name"
done
echo CHUNKS_DONE
gh release view "$TAG" --repo "$R" --json assets --jq '.assets[]|"\(.name) \(.size)"'
