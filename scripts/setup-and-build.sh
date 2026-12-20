#!/usr/bin/env bash
set -euo pipefail

PORT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="${1:-$PWD/Fable-Return-to-Albion}"

echo "==> 1. Cloning upstream Fable: Return to Albion..."
if [ ! -d "$WORK_DIR/.git" ]; then
  git clone --recursive "https://github.com/Fable2Recomp/Fable-Return-to-Albion.git" "$WORK_DIR"
fi

cd "$WORK_DIR"
git submodule update --init --recursive

echo "==> 2. Applying iOS port patches & assets..."
git apply "$PORT_DIR/patches/ios-main-repo.patch"
git -C rexglue-net apply "$PORT_DIR/patches/ios-rexglue-net.patch"
cp -f "$PORT_DIR/assets/fable.png" "$WORK_DIR/fable.png"
mkdir -p "$WORK_DIR/scripts"
cp -f "$PORT_DIR/scripts/build-ios-ipa.sh" "$WORK_DIR/scripts/build-ios-ipa.sh"
chmod +x "$WORK_DIR/scripts/build-ios-ipa.sh"

echo "==> 3. Configuring CMake for iOS ARM64..."
cmake --preset ios-arm64-release

echo "==> 4. Building & packaging Fable_Return_To_Albion_V.0.5.0.ipa..."
"$WORK_DIR/scripts/build-ios-ipa.sh"
