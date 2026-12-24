#!/usr/bin/env bash

# Assembles Espanso.app, combining:
#   - the espanso binary, built from a checkout of espanso/espanso without the "modulo" feature
#   - this repo's espanso-ui binary and its resource bundle
#
# Usage: create_bundle.sh <espanso-src-dir>
#
# Expects to be run from the espanso-mac repo root, with both already built as universal
# (arm64 + x86_64) binaries:
#   <espanso-src-dir>/target/{aarch64,x86_64}-apple-darwin/release/espanso
#   .build/release/EspansoUI               (arm64, the default --scratch-path)
#   .build-x86_64/release/EspansoUI         (x86_64)

set -Eeuf -o pipefail

readonly ESPANSO_SRC="${1:?usage: create_bundle.sh <espanso-src-dir>}"
readonly TARGET_DIR="target/mac/Espanso.app"

main() {
  local version
  version=$(awk -F '"' '/^version/ { print $2; exit }' "${ESPANSO_SRC}/espanso/Cargo.toml")

  rm -rf -- "${TARGET_DIR}"
  mkdir -p "${TARGET_DIR}/Contents/MacOS" "${TARGET_DIR}/Contents/Resources"

  sed -e "s/VERSION/${version}/" "${ESPANSO_SRC}/espanso/src/res/macos/Info.plist" \
    >"${TARGET_DIR}/Contents/Info.plist"
  /bin/echo "APPL????" >"${TARGET_DIR}/Contents/PkgInfo"
  cp -f "${ESPANSO_SRC}/espanso/src/res/macos/icon.icns" "${TARGET_DIR}/Contents/Resources/icon.icns"

  lipo -create \
    -output "${TARGET_DIR}/Contents/MacOS/espanso" \
    "${ESPANSO_SRC}/target/aarch64-apple-darwin/release/espanso" \
    "${ESPANSO_SRC}/target/x86_64-apple-darwin/release/espanso"

  lipo -create \
    -output "${TARGET_DIR}/Contents/MacOS/espanso-ui" \
    .build/release/EspansoUI \
    .build-x86_64/release/EspansoUI

  # Not architecture-specific; either build's copy is identical. espanso-ui looks for it next
  # to its own executable (Bundle.module's default lookup for a command-line tool).
  cp -R .build/release/espanso-mac_EspansoUI.bundle "${TARGET_DIR}/Contents/MacOS/"
}

main "$@"
