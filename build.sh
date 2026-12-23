#!/bin/sh
# Builds a universal (arm64 + x86_64) FabQuit.app into build/ — only needs the Command Line Tools.
set -e
cd "$(dirname "$0")"
VERSION=0.3
SPARKLE=2.10.0
APP=build/FabQuit.app
PUBLIC_ED_KEY="jVhFZue/xwLLanS6lzBoQ4NzRdEQ+Cnze6d7BBsn2Fo="

# Sparkle (auto-updates) is downloaded once into vendor/
if [ ! -d vendor/Sparkle/Sparkle.framework ]; then
  mkdir -p vendor/Sparkle
  curl -sL "https://github.com/sparkle-project/Sparkle/releases/download/$SPARKLE/Sparkle-$SPARKLE.tar.xz" | tar -xJ -C vendor/Sparkle
fi

rm -rf "$APP" && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" "$APP/Contents/Frameworks"

swiftc -O tools/mkicon/main.swift Sources/Icon.swift -o build/mkicon
build/mkicon build
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

for arch in arm64 x86_64; do
  swiftc -O -target "$arch-apple-macos26.0" -strict-concurrency=complete Sources/*.swift Sources/Noyau/*.swift -F vendor/Sparkle -framework Sparkle \
    -Xlinker -rpath -Xlinker @executable_path/../Frameworks -o "build/FabQuit-$arch"
done
lipo -create build/FabQuit-arm64 build/FabQuit-x86_64 -output "$APP/Contents/MacOS/FabQuit"
rm build/FabQuit-arm64 build/FabQuit-x86_64
ditto vendor/Sparkle/Sparkle.framework "$APP/Contents/Frameworks/Sparkle.framework"

cat > "$APP/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.fabburst.fabquit</string>
<key>CFBundleName</key><string>FabQuit</string>
<key>CFBundleDisplayName</key><string>FabQuit</string>
<key>CFBundleExecutable</key><string>FabQuit</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key><array><string>en</string><string>fr</string></array>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSApplicationCategoryType</key><string>public.app-category.utilities</string>
<key>NSHumanReadableCopyright</key><string>© 2026 fabburst</string>
<key>NSHighResolutionCapable</key><true/>
<key>SUFeedURL</key><string>https://raw.githubusercontent.com/fabburst/FabQuit/main/appcast.xml</string>
<key>SUPublicEDKey</key><string>$PUBLIC_ED_KEY</string>
<key>SUEnableAutomaticChecks</key><true/>
</dict></plist>
PL
codesign --force --deep -s "${SIGN_IDENTITY:-Fabbot Dev}" "$APP"
echo "OK: $APP"
