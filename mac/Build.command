#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
app="$tmp/Velocity.app"
dest="$app/Contents"
mkdir -p "$dest/MacOS" "$dest/Resources"
cp index.html SFX.txt fflate-LICENSE.txt "$dest/Resources/"
cp Info.plist "$dest/"
plutil -lint "$dest/Info.plist"
for arch in arm64 x86_64; do
  xcrun --sdk macosx swiftc -parse-as-library -O -swift-version 5 -target "$arch-apple-macosx13.0" -framework Cocoa -framework WebKit Velocity.swift -o "$tmp/$arch"
done
xcrun lipo -create "$tmp/arm64" "$tmp/x86_64" -output "$dest/MacOS/Velocity"
xcrun lipo "$dest/MacOS/Velocity" -verify_arch arm64 x86_64
mkdir "$tmp/Icon.iconset"
for n in 16 32 128 256 512; do
  sips -z "$n" "$n" Icon.png --out "$tmp/Icon.iconset/icon_${n}x${n}.png" >/dev/null
  sips -z "$((n*2))" "$((n*2))" Icon.png --out "$tmp/Icon.iconset/icon_${n}x${n}@2x.png" >/dev/null
done
iconutil -c icns "$tmp/Icon.iconset" -o "$dest/Resources/Icon.icns"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto -c -k --keepParent "$app" "$tmp/Velocity_v0.7.5_macOS.zip"
mv "$tmp/Velocity_v0.7.5_macOS.zip" .
echo 'Created Velocity_v0.7.5_macOS.zip in the source folder.'
