#!/bin/sh
set -e
rm -rf build GlassLab.ipa
mkdir -p build/Payload/GlassLab.app
xcrun -sdk iphoneos swiftc -target arm64-apple-ios26.0 -parse-as-library -O App.swift -o build/Payload/GlassLab.app/GlassLab
cp Info.plist build/Payload/GlassLab.app/
(cd build && zip -qr ../GlassLab.ipa Payload)
