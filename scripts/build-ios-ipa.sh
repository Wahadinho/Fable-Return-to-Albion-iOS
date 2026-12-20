#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

NCPU="$(sysctl -n hw.ncpu)"
BUILD_DIR="out/build/ios-arm64-release"
XCODE_DIR="out/build/ios-xcode"
APP_PATH="$XCODE_DIR/DerivedData/Build/Products/Release-iphoneos/FableReturnToAlbion.app"
IPA_NAME="Fable_Return_To_Albion_V.0.6.0.ipa"
IPA_PATH="$XCODE_DIR/$IPA_NAME"
BUNDLE_ID="www.vrkutak.com.frta"
ICON_SRC="$ROOT_DIR/fable.png"

echo "==> 1. Building C++ native iOS arm64 runtime targets..."
cmake --build "$BUILD_DIR" --target \
  rexruntime \
  refii_core \
  refii_runtime \
  refii_hostbridge \
  refii_generated \
  refii_bnk_extractor \
  refii_xmadecode \
  refii_binkdecode \
  refii_lua \
  refii_vfs \
  -j"$NCPU"

echo "==> 2. Building .NET NativeAOT & exporting Godot iOS project..."
dotnet build Godot/refii-launcher.csproj -c ExportRelease
./tools/godot/Godot_mono.app/Contents/MacOS/Godot --headless --path Godot --export-release "iOS" "$ROOT_DIR/$XCODE_DIR/FableReturnToAlbion.xcodeproj" || true

echo "==> 3. Updating .app bundle (refii-launcher.framework + native dylibs + .pck + icons)..."
mkdir -p "$APP_PATH/Frameworks/refii-launcher.framework"
cp -f Godot/.godot/mono/temp/bin/godot-publish-dotnet/ExportRelease-ios-arm64/refii-launcher.dylib "$APP_PATH/Frameworks/refii-launcher.framework/refii-launcher"
chmod 755 "$APP_PATH/Frameworks/refii-launcher.framework/refii-launcher"
install_name_tool -id @rpath/refii-launcher.framework/refii-launcher "$APP_PATH/Frameworks/refii-launcher.framework/refii-launcher"

cp -f "$BUILD_DIR"/lib/*.dylib "$APP_PATH/Frameworks/"
cp -f "$BUILD_DIR"/rexglue-sdk-shadow/out/mac-arm64/*.dylib "$APP_PATH/Frameworks/"
cp -f "$XCODE_DIR/FableReturnToAlbion.pck" "$APP_PATH/FableReturnToAlbion.pck"

if [ -f "$ICON_SRC" ]; then
  for icon_file in "$APP_PATH"/AppIcon*.png; do
    [ -f "$icon_file" ] || continue
    w=$(sips -g pixelWidth "$icon_file" 2>/dev/null | awk '/pixelWidth/{print $2}')
    h=$(sips -g pixelHeight "$icon_file" 2>/dev/null | awk '/pixelHeight/{print $2}')
    if [ -n "$w" ] && [ -n "$h" ]; then
      sips -z "$h" "$w" "$ICON_SRC" --out "$icon_file" >/dev/null 2>&1 || true
    fi
  done
  sips -z 1024 1024 "$ICON_SRC" --out "$APP_PATH/AppIcon1024x1024.png" >/dev/null 2>&1 || true
fi

plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$APP_PATH/Info.plist"
plutil -replace GCSupportsGameMode -bool true "$APP_PATH/Info.plist"
plutil -replace NSLocalNetworkUsageDescription -string "Used for RexNet peer-to-peer co-op multiplayer." "$APP_PATH/Info.plist"
plutil -replace UIFileSharingEnabled -bool true "$APP_PATH/Info.plist"
plutil -replace LSSupportsOpeningDocumentsInPlace -bool true "$APP_PATH/Info.plist"

echo "==> 4. Packaging unsigned IPA ($IPA_NAME)..."
rm -rf "$XCODE_DIR/Payload" "$IPA_PATH"
mkdir -p "$XCODE_DIR/Payload"
cp -R "$APP_PATH" "$XCODE_DIR/Payload/"
(cd "$XCODE_DIR" && zip -qr "$IPA_NAME" Payload)
rm -rf "$XCODE_DIR/Payload"

ls -lh "$IPA_PATH"
