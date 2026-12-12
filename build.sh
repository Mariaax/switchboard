#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf build
app=build/Payload/AppShackOffline.app
mkdir -p "$app"
sdk=$(xcrun --sdk iphoneos --show-sdk-path)
xcrun --sdk iphoneos swiftc -sdk "$sdk" -target arm64-apple-ios17.0 -parse-as-library -O AppShackOffline.swift -o "$app/AppShackOffline"
cp Info.plist Catalog.json AppIcon60x60@2x.png "$app/"
# An ad-hoc signature is not sufficient for a normal iPhone. Re-sign with your own valid provisioning profile.
codesign --force --sign - "$app"
(cd build && zip -qry AppShackOffline.ipa Payload)
echo "IPA awaiting device-specific signing: build/AppShackOffline.ipa"
