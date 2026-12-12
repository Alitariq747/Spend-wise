#!/bin/bash
# Throwaway design-draft app for the simulator. Not SpendWise.
cd "$(dirname "$0")"
A="${TMPDIR:-/tmp}/Draft.app"; rm -rf "$A"; mkdir "$A"
cat > "$A/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>com.ahmad.SpendWiseDraft</string><key>CFBundleName</key><string>Draft</string><key>CFBundleExecutable</key><string>Draft</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleVersion</key><string>1</string><key>CFBundleShortVersionString</key><string>1</string><key>LSRequiresIPhoneOS</key><true/><key>MinimumOSVersion</key><string>26.0</string><key>UILaunchScreen</key><dict/><key>UIDeviceFamily</key><array><integer>1</integer></array><key>UISupportedInterfaceOrientations</key><array><string>UIInterfaceOrientationPortrait</string></array></dict></plist>
P
xcrun -sdk iphonesimulator swiftc -swift-version 5 -parse-as-library -target arm64-apple-ios26.0-simulator -o "$A/Draft" src/*.swift 2>&1 | grep -E "error|warning: var" 
[ -f "$A/Draft" ] && xcrun simctl install 6BBE42A1-75A6-4061-B0AB-3D30B41E3393 $A && echo built
