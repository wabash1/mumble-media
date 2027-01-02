#!/usr/bin/env bash
# Builds Mumble 1.5.939 with inline media into ~/mumble-media-build.
# Keep mumble-media.patch in the same folder as this script.
set -euo pipefail
patch="$(cd "$(dirname "$0")" && pwd)/mumble-media.patch"
dir="$HOME/mumble-media-build"   # separate from the folder this repo is cloned into
[ -f "$patch" ] || { echo "Missing $patch"; exit 1; }

if command -v pacman >/dev/null; then
  sudo pacman -Syu --needed base-devel git cmake python qt5-base qt5-tools qt5-svg qt5-multimedia \
    qt5-wayland qt5-imageformats gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly \
    gst-libav boost openssl protobuf libcap libxi libxext alsa-lib libogg libsndfile opus \
    speech-dispatcher avahi poco yt-dlp yt-dlp-ejs deno ffmpeg
elif command -v apt-get >/dev/null; then
  sudo apt-get update
  sudo apt-get install git build-essential cmake pkg-config python3 qtbase5-dev qtbase5-dev-tools \
    qt5-qmake qttools5-dev qttools5-dev-tools libqt5svg5-dev qtmultimedia5-dev libqt5multimedia5-plugins \
    qt5-image-formats-plugins gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
    gstreamer1.0-libav libboost-dev libssl-dev libprotobuf-dev protobuf-compiler libprotoc-dev libcap-dev \
    libxi-dev libasound2-dev libogg-dev libsndfile1-dev libopus-dev libspeechd-dev \
    libavahi-compat-libdnssd-dev libpoco-dev yt-dlp ffmpeg
else
  echo "Only Arch-based and Debian/Ubuntu-based systems are covered."; exit 1
fi

[ -d "$dir" ] || git clone --recursive --branch v1.5.939 https://github.com/mumble-voip/mumble.git "$dir"
cd "$dir"
git checkout -q . && git clean -qfd -e build   # reset this dedicated copy before patching
git apply "$patch"
# so that this build can tell when the repository has a newer release
here="$(dirname "$patch")"
release="$(git -C "$here" tag -l 'v1.5.939-*' 2>/dev/null | sed 's/.*-//' | sort -n | tail -1)"
slug="$(git -C "$here" remote get-url origin 2>/dev/null | sed -E 's#^.*github\.com[:/]##; s#\.git$##')"
cmake -S . -B build -DBUILD_NUMBER=939 -Dmedia-release="${release:-0}" -Dmedia-repo="$slug" -DCMAKE_BUILD_TYPE=Release -Dserver=OFF -Dice=OFF -Doverlay-xcompile=OFF \
  -Dwarnings-as-errors=OFF -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$(nproc)"
echo "Done. Start it with: $dir/build/mumble"
