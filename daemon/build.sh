#!/usr/bin/env bash
# Build wink-relay-manager with this repo's patch applied.
#
#   daemon/build.sh [path-to-android-ndk-r22b]
#
# Clones the upstream source at the commit the patch was made against,
# applies wink-relay-manager-ha-sensors.patch, and builds it with Android NDK
# r22b (the toolchain the upstream 1.3 binary was built with). Without an NDK
# path it downloads r22b for Linux into daemon/.cache (about 1 GB unpacked).
# The result is daemon/out/wink_manager, an ARM binary for the Relay.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
UPSTREAM=https://github.com/jimpastos/wink-relay-manager.git
COMMIT=f664e2a52cef44a6627f1c1faef8584f36b6bacc   # tag v1.3
# The checksum Google publishes for android-ndk-r22b-linux-x86_64.zip.
NDK_SHA1=9ece64c7f19763dd67320d512794969930fce9dc
NDK="${1:-}"

if [[ -z "$NDK" ]]; then
  NDK="$HERE/.cache/android-ndk-r22b"
  if [[ ! -x "$NDK/ndk-build" ]]; then
    mkdir -p "$HERE/.cache"
    echo "==> downloading Android NDK r22b"
    curl -fL -o "$HERE/.cache/ndk.zip" https://dl.google.com/android/repository/android-ndk-r22b-linux-x86_64.zip
    echo "$NDK_SHA1  $HERE/.cache/ndk.zip" | sha1sum -c - >/dev/null \
      || { echo "the NDK download does not match its checksum: run this again" >&2; exit 1; }
    # Unpack beside the cache and move it in whole, so an interrupted unzip
    # is never mistaken for a complete NDK on the next run.
    rm -rf "$HERE/.cache/unpack"
    mkdir -p "$HERE/.cache/unpack"
    (cd "$HERE/.cache/unpack" && unzip -q ../ndk.zip)
    rm -rf "$NDK"
    mv "$HERE/.cache/unpack/android-ndk-r22b" "$NDK"
    rm -rf "$HERE/.cache/unpack" "$HERE/.cache/ndk.zip"
  fi
fi
[[ -x "$NDK/ndk-build" ]] || { echo "no ndk-build in $NDK" >&2; exit 1; }
# The build runs from another folder, so a relative path would be lost.
NDK="$(cd "$NDK" && pwd)"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "==> fetching upstream at $COMMIT"
git clone -q "$UPSTREAM" "$WORK/src"
git -C "$WORK/src" checkout -q "$COMMIT"
patch -d "$WORK/src" -p1 < "$HERE/wink-relay-manager-ha-sensors.patch"

echo "==> building"
(cd "$WORK/src" && "$NDK/ndk-build" NDK_APPLICATION_MK=./Application.mk NDK_PROJECT_PATH=. -j4)

mkdir -p "$HERE/out"
cp -f "$WORK/src/libs/armeabi-v7a/wink_manager" "$HERE/out/wink_manager"
file "$HERE/out/wink_manager" || true
md5sum "$HERE/out/wink_manager"
