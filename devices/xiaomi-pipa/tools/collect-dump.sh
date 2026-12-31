#!/bin/sh
# Read-only: collects what the port needs from a Xiaomi Pad 6 still running
# stock MIUI 14 (Android) into ../pipa-dump/. Nothing is written to the tablet.
# Needs USB debugging on, and root for the raw block devices (OrangeFox
# recovery or `adb root` on a debug build).
#   sh devices/xiaomi-pipa/tools/collect-dump.sh ../pipa-dump
set -eu
OUT=${1:-../pipa-dump}
mkdir -p "$OUT"

# Panel variant: CSOT -> qcom,mdss_dsi_m82_42_02_0b_dual_dphy_video
#                Tianma -> qcom,mdss_dsi_m82_36_02_0a_dual_dphy_video
adb shell grep -o 'msm_drm[^ ]*' /proc/cmdline | tee "$OUT/panel-cmdline.txt"

adb shell 'ls -l /dev/block/by-name/' > "$OUT/by-name.txt" || true

# Boot chain + the dynamic partitions (super) and, if you also want a full
# Android backup, userdata. The small ones are quick; super is several GB.
for p in boot_a boot_b dtbo_a dtbo_b vbmeta_a vbmeta_b super; do
	adb pull "/dev/block/by-name/$p" "$OUT/$p.img" || echo "skip $p"
done

echo "Dump in $OUT. Keep it off the tablet."
