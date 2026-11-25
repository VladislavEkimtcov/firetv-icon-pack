#!/usr/bin/env bash
# Installs build/firetv-icons.apk to a Fire TV or Android TV device.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

TV=${TV:-${ADB_SERIAL:-10.0.0.12:5555}}
while [[ $# -gt 0 ]]; do
  case "$1" in
    --tv) TV="$2"; shift 2 ;;
    --build) ./build.sh; shift ;;
    *) echo "usage: $0 [--tv <ip:port>] [--build]" >&2; exit 1 ;;
  esac
done

if [[ ! -f build/firetv-icons.apk ]]; then
  ./build.sh
fi

echo "Installing to $TV..."
adb -s "$TV" install -r build/firetv-icons.apk

echo "Installed Line Art TV Icons successfully."
