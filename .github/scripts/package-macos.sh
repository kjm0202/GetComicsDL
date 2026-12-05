#!/bin/bash
# Run from apps/getcomicsdl_app on a disposable macOS runner.
set -euo pipefail

: "${MACOS_CERTIFICATE_P12_BASE64:?Missing Developer ID Application PKCS#12}"
: "${MACOS_CERTIFICATE_PASSWORD:?Missing PKCS#12 password}"
: "${APPLE_NOTARY_KEY_BASE64:?Missing App Store Connect team API private key}"
: "${APPLE_NOTARY_KEY_ID:?Missing API key ID}"
: "${APPLE_NOTARY_ISSUER_ID:?Missing API issuer ID}"

umask 077
work=$(mktemp -d)
keychain="$work/release.keychain-db"
password=$(openssl rand -hex 32)
trap 'security delete-keychain "$keychain" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT

printf '%s' "$MACOS_CERTIFICATE_P12_BASE64" | base64 -D > "$work/cert.p12"
printf '%s' "$APPLE_NOTARY_KEY_BASE64" | base64 -D > "$work/notary.p8"
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 21600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
security import "$work/cert.p12" -k "$keychain" -P "$MACOS_CERTIFICATE_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -k "$password" "$keychain" >/dev/null
# The runner is ephemeral. Keep the login keychain available for intermediates.
security list-keychains -d user -s "$keychain" "$HOME/Library/Keychains/login.keychain-db"
identity=$(security find-identity -v -p codesigning "$keychain" | awk '/"Developer ID Application:/ { print $2 }')
[[ "$identity" =~ ^[[:xdigit:]]{40}$ ]] || { echo 'Expected one valid Developer ID Application identity.' >&2; exit 1; }

stage="$work/image"
app="$stage/GetComicsDL.app"
mkdir -m 755 "$stage"
ditto build/macos/Build/Products/Release/GetComicsDL.app "$app"
sign=(codesign --force --timestamp --keychain "$keychain" --sign "$identity")
# Re-sign Sparkle's nested helpers before the framework with our Developer ID.
sparkle="$app/Contents/Frameworks/Sparkle.framework/Versions/Current"
for helper in "$sparkle"/XPCServices/*.xpc "$sparkle/Autoupdate" "$sparkle/Updater.app"; do
  "${sign[@]}" --options runtime --preserve-metadata=entitlements "$helper"
done
# Sign the embedded native libraries before sealing their containing bundles.
while IFS= read -r -d '' item; do
  "${sign[@]}" --options runtime "$item"
done < <(find "$app/Contents/Frameworks" -depth \( -type d -name '*.framework' -o -type f -name '*.dylib' \) -print0)
"${sign[@]}" --options runtime --entitlements macos/Runner/Release.entitlements "$app"
codesign --verify --deep --strict --all-architectures "$app"

umask 022
ln -s /Applications "$stage/Applications"
dmg="$1"
hdiutil create -volname GetComicsDL -srcfolder "$stage" -fs HFS+ -format UDZO "$dmg"
"${sign[@]}" "$dmg"
auth=(--key "$work/notary.p8" --key-id "$APPLE_NOTARY_KEY_ID" --issuer "$APPLE_NOTARY_ISSUER_ID")
xcrun notarytool submit "$dmg" "${auth[@]}" --wait --output-format json > "$work/notary.json"
if [[ "$(plutil -extract status raw "$work/notary.json")" != Accepted ]]; then
  submission=$(plutil -extract id raw "$work/notary.json")
  xcrun notarytool log "$submission" "${auth[@]}"
  exit 1
fi
xcrun stapler staple "$dmg"
xcrun stapler validate "$dmg"
spctl --assess --type open --context context:primary-signature --verbose=2 "$dmg"
