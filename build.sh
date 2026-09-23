#!/bin/sh
# Builds a universal (arm64 + x86_64) QuitAll.app into build/ — only needs the Command Line Tools.
set -e
cd "$(dirname "$0")"
VERSION=0.1.0
APP=build/QuitAll.app
rm -rf "$APP" && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swift make_icon.swift build
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos14" Sources/*.swift -o "build/QuitAll-$arch"
done
lipo -create build/QuitAll-arm64 build/QuitAll-x86_64 -output "$APP/Contents/MacOS/QuitAll"
rm build/QuitAll-arm64 build/QuitAll-x86_64

cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.fabburst.quitall</string>
<key>CFBundleName</key><string>QuitAll</string>
<key>CFBundleExecutable</key><string>QuitAll</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>fr</string></array>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
<key>NSHumanReadableCopyright</key><string>© 2026 fabburst</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PL
codesign --force -s - "$APP"
echo "OK: $APP"
