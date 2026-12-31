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

# The pad ships with one of two panels; each needs its own device tree and the
# device package offers them as the kernel variants "csot" and "tianma".
# The CI cannot read the tablet, so it builds csot unless told otherwise:
#   PIPA_PANEL=tianma sh devices/xiaomi-pipa/build.sh
PANEL=${PIPA_PANEL:-csot}
case "$PANEL" in
	csot|tianma) ;;
	*) echo "PIPA_PANEL must be csot or tianma" >&2; exit 1 ;;
esac

mkdir -p "$APORTS/device/testing"
for p in device-xiaomi-pipa linux-xiaomi-pipa firmware-xiaomi-pipa; do
	rm -rf "$APORTS/device/testing/$p"
	cp -r "$D/pmaports/$p" "$APORTS/device/testing/"
done
cp "$D"/kernel/*.patch "$K/"

pmbootstrap config device xiaomi-pipa
pmbootstrap config kernel "$PANEL"
pmbootstrap checksum linux-xiaomi-pipa device-xiaomi-pipa firmware-xiaomi-pipa
pmbootstrap build --arch aarch64 linux-xiaomi-pipa device-xiaomi-pipa firmware-xiaomi-pipa
