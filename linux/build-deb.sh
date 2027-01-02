#!/usr/bin/env bash
# Builds the Ubuntu .deb into ./out. Run from the repository root.
set -euo pipefail
root="$PWD"
release=0
[ "${GITHUB_REF_TYPE:-}" = tag ] && release="${GITHUB_REF_NAME##*-}"
src="${SRC:-$root/mumble}"
[ -d "$src" ] || git clone --recursive --branch v1.5.939 https://github.com/mumble-voip/mumble.git "$src"
git -C "$src" apply --reverse --check "$root/mumble-media.patch" 2>/dev/null || git -C "$src" apply "$root/mumble-media.patch"

cmake -S "$src" -B "$src/build" -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/opt/mumble-media \
  -Dserver=OFF -Dice=OFF -Doverlay=OFF -Doverlay-xcompile=OFF -Dwarnings-as-errors=OFF \
  -DBUILD_NUMBER=939 -Dmedia-release="$release" -Dmedia-repo="${GITHUB_REPOSITORY:-}"
cmake --build "$src/build" -j"$(nproc)"

stage="$(mktemp -d)"
chmod 755 "$stage"
DESTDIR="$stage" cmake --install "$src/build" >/dev/null
rm -rf "$stage/opt/mumble-media/share/applications" "$stage/opt/mumble-media/share/metainfo"
bin="$(find "$stage/opt/mumble-media" -type f -name mumble -perm -u+x | head -1)"
[ -n "$bin" ] || { echo "mumble binary not found"; exit 1; }

mkdir -p "$stage/usr/bin" "$stage/usr/share/applications" "$stage/usr/share/doc/mumble-media" "$stage/DEBIAN"
printf '#!/bin/sh\nexec %s "$@"\n' "${bin#"$stage"}" > "$stage/usr/bin/mumble-media"
chmod 755 "$stage/usr/bin/mumble-media"
printf '[Desktop Entry]\nType=Application\nName=Mumble Media\nExec=mumble-media %%u\nIcon=mumble\nCategories=Network;AudioVideo;Chat;\n' \
  > "$stage/usr/share/applications/mumble-media.desktop"
cp "$src/LICENSE" "$stage/usr/share/doc/mumble-media/copyright"

work="$(mktemp -d)"
mkdir "$work/debian"
echo "Source: mumble-media" > "$work/debian/control"
depends="$(cd "$work" && find "$stage/opt" -type f \( -name mumble -o -name '*.so*' \) -exec \
  dpkg-shlibdeps -O --ignore-missing-info {} + 2>/dev/null | sed 's/^shlibs:Depends=//')"

cat > "$stage/DEBIAN/control" <<CONTROL
Package: mumble-media
Version: 1.5.939-$release
Architecture: amd64
Maintainer: mumble-media maintainers <noreply@example.com>
Depends: $depends, libqt5multimedia5-plugins, qt5-image-formats-plugins, gstreamer1.0-plugins-good, gstreamer1.0-plugins-bad, gstreamer1.0-libav, ffmpeg
Recommends: yt-dlp, gstreamer1.0-plugins-ugly
Description: Unofficial Mumble client with inline media
CONTROL
mkdir -p "$root/out"
dpkg-deb --root-owner-group --build "$stage" "$root/out/mumble-media_1.5.939-${release}_ubuntu24.04_amd64.deb"
