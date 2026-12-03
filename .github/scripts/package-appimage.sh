#!/usr/bin/env bash
set -euo pipefail

output=$1
bundle=build/linux/x64/release/bundle
id=kr.ven0m.getcomicsdl
test -x "$bundle/GetComicsDL"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
appdir="$work/AppDir"
cp -a "$bundle" "$appdir"
# Preserve the Flutter runner's paths to its adjacent data and lib directories.
ln -s GetComicsDL "$appdir/AppRun"
ln -s "share/applications/$id.desktop" "$appdir/$id.desktop"
ln -s "share/icons/hicolor/256x256/apps/$id.png" "$appdir/$id.png"
ln -s "$id.png" "$appdir/.DirIcon"
desktop-file-validate "$appdir/$id.desktop"
test -s "$appdir/.DirIcon"

curl --fail --location --retry 3 --output "$work/runtime" \
  https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
echo "2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d  $work/runtime" | sha256sum --check
mksquashfs "$appdir" "$work/payload" -noappend -all-root -comp gzip -no-progress
cat "$work/runtime" "$work/payload" > "$output"
chmod +x "$output"
image=$(realpath "$output")
cd "$work"
"$image" --appimage-extract >/dev/null
test -x squashfs-root/AppRun
test -f squashfs-root/data/flutter_assets/AssetManifest.bin
ldd squashfs-root/GetComicsDL > dependencies.txt
if grep -F 'not found' dependencies.txt; then exit 1; fi
