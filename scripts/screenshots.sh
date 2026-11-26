#!/bin/bash
# Screenshots of every screen on several iPhone and iPad simulators, to check
# layouts (nothing cropped or stretched). Uses the debug-only -screen argument.
#
#   ./generate.sh && scripts/screenshots.sh        → screenshots/<device>/<screen>.png
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICES=${DEVICES:-"iPhone SE (3rd generation)|iPhone 17|iPhone 17 Pro Max|iPad mini (A17 Pro)|iPad (A16)|iPad Pro 13-inch (M5)"}
SCREENS=${SCREENS:-"Splash Onboarding Gender Age Weight Height Goals Level Name Finish Paywall Menu Records Description Exercise Complete Settings"}
OUT=screenshots
BUNDLE=com.getbend.stretch

xcodebuild build -project InYoga.xcodeproj -scheme InYoga -configuration Debug \
  -destination "generic/platform=iOS Simulator" -derivedDataPath build/screens \
  -scmProvider system CODE_SIGNING_ALLOWED=NO -quiet
APP=build/screens/Build/Products/Debug-iphonesimulator/InYoga.app

RUNTIME=$(xcrun simctl list runtimes -j | python3 -c "
import json,sys
rs=[r for r in json.load(sys.stdin)['runtimes'] if r['platform']=='iOS' and r['isAvailable']]
print(rs[-1]['identifier'])")

IFS='|' read -ra LIST <<< "$DEVICES"
for NAME in "${LIST[@]}"; do
  TYPE=$(xcrun simctl list devicetypes -j | python3 -c "
import json,sys
want='''$NAME'''
ts=json.load(sys.stdin)['devicetypes']
exact=[t for t in ts if t['name']==want]
# Fall back to the newest model of the same family (e.g. iPad Pro 13-inch (M4)).
fam=[t for t in ts if t['name'].startswith(want.split(' (')[0])]
print((exact or fam[-1:] or [{'identifier':''}])[0]['identifier'])")
  [ -z "$TYPE" ] && { echo "skip $NAME (not available)"; continue; }
  UDID=$(xcrun simctl create "Shots $NAME" "$TYPE" "$RUNTIME")
  xcrun simctl boot "$UDID"
  xcrun simctl bootstatus "$UDID" -b >/dev/null
  xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 || true
  xcrun simctl install "$UDID" "$APP"
  DIR="$OUT/$(echo "$NAME" | tr ' ()' '_--' | tr -s '_-')"
  mkdir -p "$DIR"
  for S in $SCREENS; do
    xcrun simctl launch --terminate-running-process "$UDID" "$BUNDLE" -screen "$S" >/dev/null
    sleep 6
    xcrun simctl io "$UDID" screenshot "$DIR/$S.png" >/dev/null 2>&1
    echo "$NAME: $S"
  done
  xcrun simctl shutdown "$UDID"; xcrun simctl delete "$UDID"
done
echo "Saved in $OUT/"
