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
install -m 755 linux/appimage/AppRun "$appdir/AppRun"
ln -s "share/applications/$id.desktop" "$appdir/$id.desktop"
ln -s "share/icons/hicolor/256x256/apps/$id.png" "$appdir/$id.png"
ln -s "$id.png" "$appdir/.DirIcon"
desktop-file-validate "$appdir/$id.desktop"
test -s "$appdir/.DirIcon"

curl --fail --location --retry 3 --output "$work/runtime" \
  https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64
echo "2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d  $work/runtime" | sha256sum --check
if [[ -n "${UPDATE_PUBLIC_KEY:-}" ]]; then
  : "${GITHUB_REPOSITORY:?}" "${APP_VERSION:?}"
  base="https://github.com/$GITHUB_REPOSITORY/releases"
  asset="GetComicsDL-v$APP_VERSION-linux.AppImage"
  [[ "$(basename "$output")" == "$asset" ]]
  update_info="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|GetComicsDL-*-linux.AppImage.zsync"
  # Keep the ELF segment layout intact when filling the runtime's reserved slot.
  read -r field_size field_offset < <(objdump -h "$work/runtime" | awk '$2 == ".upd_info" {print $3, $6}')
  (( ${#update_info} < 16#$field_size ))
  printf '%s' "$update_info" | dd of="$work/runtime" bs=1 seek=$((16#$field_offset)) conv=notrunc status=none
  mkdir -p "$appdir/update"
  cp linux/appimage/update.py "$appdir/update/"
  python3 - "$appdir/update" "$base" <<'PYCONFIG'
import base64, json, os, pathlib, sys
tools = pathlib.Path(sys.argv[1])
key = base64.b64decode(os.environ["UPDATE_PUBLIC_KEY"], validate=True)
if len(key) != 32:
    raise ValueError("Expected a raw Ed25519 public key")
der = bytes.fromhex("302a300506032b6570032100") + key
(tools / "public.pem").write_text("-----BEGIN PUBLIC KEY-----\n" + base64.b64encode(der).decode() + "\n-----END PUBLIC KEY-----\n")
(tools / "config.json").write_text(json.dumps({"base": sys.argv[2], "version": os.environ["APP_VERSION"]}))
PYCONFIG
  curl --fail --location --retry 3 -o "$work/zsync2" \
    https://github.com/AppImageCommunity/zsync2/releases/download/2.0.0-alpha-1-20250926/zsync2-93-fc62ae7-x86_64.AppImage
  echo "d2001049bf7d22fa85fff2c6096b0c7b7ec398e0e67cdb20cc59c6c51435a361  $work/zsync2" | sha256sum --check
  chmod +x "$work/zsync2"
  (cd "$work" && ./zsync2 --appimage-extract >/dev/null)
  # Keep the client, its bundled runtime libraries and license notices.
  client="$appdir/update/zsync2"
  mkdir -p "$client/usr/bin" "$client/usr/lib"
  cp -a "$work/squashfs-root/AppRun" "$client/"
  cp "$work/squashfs-root/usr/bin/zsync2" "$client/usr/bin/"
  cp "$work/squashfs-root/usr/lib/"{libssl.so.1.1,libcrypto.so.1.1,libgcrypt.so.20} "$client/usr/lib/"
  cp -a "$work/squashfs-root/usr/share/doc" "$client/"
  rm -rf "$work/squashfs-root"
  "$client/AppRun" --version
  python3 ../../.github/scripts/test-appimage-update.py "$client"
fi

mksquashfs "$appdir" "$work/payload" -noappend -all-root -comp gzip -no-progress
cat "$work/runtime" "$work/payload" > "$output"
chmod +x "$output"
image=$(realpath "$output")
if [[ -n "${UPDATE_PUBLIC_KEY:-}" ]]; then
  test "$("$image" --appimage-updateinformation)" = "$update_info"
  zsyncmake -u "$base/download/v$APP_VERSION/$asset" -f "$asset" -o "$image.zsync" "$image"
fi
cd "$work"
"$image" --appimage-extract >/dev/null
test -x squashfs-root/AppRun
test -f squashfs-root/data/flutter_assets/AssetManifest.bin
ldd squashfs-root/GetComicsDL > dependencies.txt
if grep -F 'not found' dependencies.txt; then exit 1; fi
