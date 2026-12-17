#!/bin/zsh
# Builds "AH Image Studio.app" in mac-app/build/. Pass --install to copy it to /Applications.
set -euo pipefail
cd "${0:A:h}"
APP="build/AH Image Studio.app"
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/icon.iconset

swiftc -O -o "$APP/Contents/MacOS/AH Image Studio" main.swift -framework AppKit -framework WebKit

swift make-icon.swift ../image-studio/assets/ah-icon.png build/icon-1024.png
for s in 16 32 128 256 512; do
  sips -z $s $s build/icon-1024.png --out "build/icon.iconset/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) build/icon-1024.png --out "build/icon.iconset/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns build/icon.iconset -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>AH Image Studio</string>
  <key>CFBundleDisplayName</key><string>AH Image Studio</string>
  <key>CFBundleIdentifier</key><string>com.alexmaxham.ah-image-studio</string>
  <key>CFBundleExecutable</key><string>AH Image Studio</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.graphics-design</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST

xattr -cr "$APP"
codesign --force --deep --sign - "$APP"
echo "Built $APP"

if [[ "${1:-}" == "--install" ]]; then
  osascript -e 'tell application "AH Image Studio" to quit' >/dev/null 2>&1 || true
  rm -rf "/Applications/AH Image Studio.app"
  ditto "$APP" "/Applications/AH Image Studio.app"
  echo "Installed to /Applications"
fi
