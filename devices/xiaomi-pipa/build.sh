#!/bin/sh
# Builds the Xiaomi Pad 6 (pipa) packages with pmbootstrap:
#   linux-xiaomi-pipa   Linux 7.2.4 + the patches in kernel/
#   device-xiaomi-pipa  device package (both panel variants, UCM, udev rules)
#   firmware-xiaomi-pipa  ADSP/CDSP/SLPI/GPU/touch/amp firmware (prebuilt tarball)
# The release (port-images.yml) runs it with the Cheip shell already built:
#   build.sh <pmaports-dir> <repo-dir>
# By hand it only needs pmbootstrap init done once (device xiaomi-pipa).
set -eu
D=$(dirname "$(readlink -f "$0")")
APORTS=${1:-$(pmbootstrap config aports)}
K="$APORTS/device/testing/linux-xiaomi-pipa"

mkdir -p "$APORTS/device/testing"
cp -r "$D/pmaports/device-xiaomi-pipa" "$D/pmaports/linux-xiaomi-pipa" \
	"$D/pmaports/firmware-xiaomi-pipa" "$APORTS/device/testing/"
cp "$D"/kernel/*.patch "$K/"

pmbootstrap checksum linux-xiaomi-pipa device-xiaomi-pipa firmware-xiaomi-pipa
pmbootstrap build --arch aarch64 linux-xiaomi-pipa device-xiaomi-pipa firmware-xiaomi-pipa
