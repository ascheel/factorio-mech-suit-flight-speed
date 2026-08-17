#!/usr/bin/env bash

VERSION="$(grep -oP '"version"\s*:\s*"\K[^"]+' mech-suit-flight-speed/info.json)"
DIRNAME="mech-suit-flight-speed_${VERSION}"
ZIPNAME="${DIRNAME}.zip"
mkdir -p "tmp/${DIRNAME}"
cp -r mech-suit-flight-speed/* "tmp/${DIRNAME}"

pushd "tmp"
rm -f *.zip
zip -r "${ZIPNAME}" "${DIRNAME}"
rm -rf "${DIRNAME}"
popd
echo "Package created: ${ZIPNAME}"
