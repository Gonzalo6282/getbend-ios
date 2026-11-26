#!/bin/bash
# Creates InYoga.xcodeproj from project.yml. No Homebrew needed:
# the first run downloads XcodeGen into .tools/ (checked against its SHA-256).
#
#   ./generate.sh          then open InYoga.xcodeproj
set -euo pipefail
cd "$(dirname "$0")"

VERSION=2.48.0
SHA256=620c9f0dc10849f94728ab5df52d225ebab8187439dd6fee1925e59e80dff892
DIR=".tools/xcodegen-$VERSION"
BIN="$DIR/xcodegen/bin/xcodegen"

if [ ! -x "$BIN" ]; then
  echo "Downloading XcodeGen ${VERSION}..."
  mkdir -p "$DIR"
  ZIP="$DIR/xcodegen.zip"
  curl -fsSL -o "$ZIP" "https://github.com/yonaskolb/XcodeGen/releases/download/$VERSION/xcodegen.zip"
  echo "$SHA256  $ZIP" | shasum -a 256 -c - >/dev/null || { echo "Checksum mismatch, stopping."; rm -f "$ZIP"; exit 1; }
  unzip -q -o "$ZIP" -d "$DIR"
  rm "$ZIP"
  # Downloaded with curl, so macOS doesn't quarantine it; clear it anyway.
  xattr -dr com.apple.quarantine "$DIR" 2>/dev/null || true
fi

"$BIN" generate --spec project.yml
echo "Done. Open InYoga.xcodeproj"
