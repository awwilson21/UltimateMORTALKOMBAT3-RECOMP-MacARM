#!/usr/bin/env bash
# make_app.sh <dist dir> <SDL2 prefix> <SDL3 prefix>
# Wraps the built binary in <dist>/MKRecomp.app and copies SDL2 + SDL3 inside it, so the bundle
# runs on a Mac without Homebrew. roms/, recomp/, saves/ and mk_recomp.ini stay beside the bundle.
set -e
DIST=$(cd "$1" && pwd)
SDL2=$(cd "$2" && pwd)
SDL3=$(cd "$3" && pwd)
APP="$DIST/MKRecomp.app"
MACOS="$APP/Contents/MacOS"
FW="$APP/Contents/Frameworks"
VERSION=$(date +%Y.%m.%d)

rm -rf "$APP"
mkdir -p "$MACOS" "$FW"

cp "$DIST/MKRecomp" "$MACOS/MKRecomp"
cp "$SDL2/lib/libSDL2-2.0.0.dylib" "$FW/"
chmod u+w "$FW/libSDL2-2.0.0.dylib"

INSTALL_NAME=@rpath/libSDL2-2.0.0.dylib
install_name_tool -id "$INSTALL_NAME" "$FW/libSDL2-2.0.0.dylib"
OLD=$(otool -L "$MACOS/MKRecomp" | awk '/libSDL2-2\.0\.0\.dylib/ {print $1; exit}')
install_name_tool -change "$OLD" "$INSTALL_NAME" "$MACOS/MKRecomp"
# already added by an earlier pass? -add_rpath fails then, so only add it if missing
otool -l "$MACOS/MKRecomp" | grep -q "path @executable_path/../Frameworks " ||
  install_name_tool -add_rpath @executable_path/../Frameworks "$MACOS/MKRecomp"

# sdl2-compat loads SDL3 with dlopen("@loader_path/libSDL3.dylib") at runtime, not as a linked
# dependency, so it has to sit next to libSDL2 in Frameworks (no install name change needed)
cp "$SDL3/lib/libSDL3.0.dylib" "$FW/"
ln -s libSDL3.0.dylib "$FW/libSDL3.dylib"
install_name_tool -id @rpath/libSDL3.0.dylib "$FW/libSDL3.0.dylib" 2>/dev/null || chmod u+w "$FW/libSDL3.0.dylib" && install_name_tool -id @rpath/libSDL3.0.dylib "$FW/libSDL3.0.dylib"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key>
	<string>MKRecomp</string>
	<key>CFBundleDisplayName</key>
	<string>Mortal Kombat Recomp</string>
	<key>CFBundleIdentifier</key>
	<string>com.mortalkombatrecomp.app</string>
	<key>CFBundleExecutable</key>
	<string>MKRecomp</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleShortVersionString</key>
	<string>$VERSION</string>
	<key>CFBundleVersion</key>
	<string>$VERSION</string>
	<key>LSMinimumSystemVersion</key>
	<string>11.0</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.arcade-games</string>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
PLIST

# arm64 requires at least an ad-hoc signature; install_name_tool invalidated the originals
codesign --force --sign - "$FW/libSDL2-2.0.0.dylib" >/dev/null 2>&1
codesign --force --sign - "$FW/libSDL3.0.dylib" >/dev/null 2>&1
codesign --force --sign - "$APP" >/dev/null 2>&1
echo "$APP"
