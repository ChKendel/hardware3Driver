#!/bin/sh
# Downloads FluidNC v4.0.0 from the official release and puts the files
# next to upload.sh and upload_gpio.sh, plus index.html.gz for the web UI
# (doc/03_Flashing.md, step 1; upload of the web UI in
# doc/04_FluidNC_Configuration.md). The SHA-256 sum of the zip is given
# below; if it does not match, the script aborts.
#
# Usage:  sh download_fluidnc.sh      Needs curl, sha256sum, python3.
set -e
VERSION=v4.0.0
ZIP=fluidnc-$VERSION-posix.zip
URL=https://github.com/bdring/FluidNC/releases/download/$VERSION/$ZIP
SHA256=7b4855814fec4ce5dad38cd59b911bb3ac6cf2531e023201b406a995716096cd

cd "$(dirname "$0")"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

curl -fsSL -o "$TMP/$ZIP" "$URL"
echo "$SHA256  $TMP/$ZIP" | sha256sum -c --quiet -
python3 -m zipfile -e "$TMP/$ZIP" "$TMP"

D="$TMP/fluidnc-$VERSION-posix"
cp "$D/common/boot_app0.bin" boot_app0.bin
cp "$D/wifi/bootloader.bin" bootloader.bin
cp "$D/wifi/partitions.bin" partitions.bin
cp "$D/wifi/firmware.bin" firmware400.bin
cp "$D/wifi/index.html.gz" index.html.gz
echo "FluidNC $VERSION is ready: boot_app0.bin bootloader.bin partitions.bin firmware400.bin index.html.gz"
