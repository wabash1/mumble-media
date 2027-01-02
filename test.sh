#!/usr/bin/env bash
# Usage: ./test.sh [update.zip]   Unpacks the update into this repo, builds it and runs it.
set -euo pipefail
repo="$(cd "$(dirname "$0")" && pwd)"
dir="$HOME/mumble-media-build"

if [ $# -gt 0 ]; then
  [ -f "$1" ] || { echo "No such file: $1"; exit 1; }
  unzip -o "$1" -d "$repo"
fi

[ -d "$dir" ] || git clone --recursive --branch v1.5.939 https://github.com/mumble-voip/mumble.git "$dir"
cd "$dir"
git reset -q && git checkout -q . && git clean -qfd -e build   # this copy is only for building
git apply "$repo/mumble-media.patch"
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_NUMBER=939 -Dserver=OFF -Dice=OFF -Doverlay-xcompile=OFF \
  -Dwarnings-as-errors=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$(nproc)"

echo "Build OK. Starting Mumble (close any other copy first)..."
exec ./build/mumble
