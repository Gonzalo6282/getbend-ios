#!/bin/zsh
# GetBend 1.1: App Store screenshots for iPad 13" (7, framed) and Apple Watch (3, as shot).
# Takes about 15 minutes. Writes ~/Desktop/GetBendShots/raw/ and ~/Desktop/GetBendShots/asc/{ipad,watch}/.
cd "${0:A:h}/../.."
OUT=~/Desktop/GetBendShots; LOG=$OUT/log.txt; rm -rf $OUT/raw $OUT/asc; mkdir -p $OUT/raw/ipad $OUT/raw/watch $OUT/asc/watch
echo "started $(date)" > $LOG
echo "Making the Xcode project…"
./generate.sh >> $LOG 2>&1
echo "Building the screenshot version of GetBend (a few minutes)…"
SP=$(ls -dt ~/Library/Developer/Xcode/DerivedData/InYoga-*/SourcePackages 2>/dev/null | head -1)
EXTRA=(); [[ -n $SP ]] && EXTRA=(-clonedSourcePackagesDirPath "$SP" -disableAutomaticPackageResolution)
xcodebuild -project InYoga.xcodeproj -scheme InYoga -configuration Debug -destination "generic/platform=iOS Simulator" \
  -derivedDataPath build/shots -scmProvider xcode $EXTRA build -quiet > $OUT/build.log 2>&1
echo "build exit $?" >> $LOG; grep "error:" $OUT/build.log | sort -u >> $LOG
APP=build/shots/Build/Products/Debug-iphonesimulator/InYoga.app
WAPP=build/shots/Build/Products/Debug-watchsimulator/GetBendWatch.app
BUNDLE=com.getbend.stretch; WB=com.getbend.stretch.watchkitapp
xcrun simctl list devices available > $OUT/simulators.txt
IPAD=$(grep -oE "iPad Pro 13-inch \([^)]*\)" $OUT/simulators.txt | sort -V | tail -1)
WATCH=$(grep -oE "Apple Watch Ultra [0-9]+ \(49mm\)" $OUT/simulators.txt | sort -V | tail -1)
[[ -z $WATCH ]] && WATCH=$(grep -oE "Apple Watch Series [0-9]+ \(46mm\)" $OUT/simulators.txt | sort -V | tail -1)
echo "iPad: $IPAD / Watch: $WATCH" >> $LOG
ARGS=(-premium -demoProgress -AppleLanguages "(en)" -AppleLocale en_US)
{
echo "Apple Watch screens…"
xcrun simctl boot "$WATCH"; xcrun simctl bootstatus "$WATCH" -b >/dev/null
xcrun simctl status_bar "$WATCH" override --time 9:41
xcrun simctl install "$WATCH" "$WAPP"
for S in home timer done; do
  xcrun simctl terminate "$WATCH" $WB
  xcrun simctl launch "$WATCH" $WB -watchDemo $S -watchExercise 0
  [[ $S == timer ]] && sleep 16 || sleep 8
  xcrun simctl io "$WATCH" screenshot $OUT/raw/watch/$S.png
  echo "watch $S"
done
xcrun simctl shutdown "$WATCH"
echo "iPad screens…"
xcrun simctl boot "$IPAD"; xcrun simctl bootstatus "$IPAD" -b >/dev/null
xcrun simctl ui "$IPAD" appearance light
xcrun simctl status_bar "$IPAD" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3
shoot() { # name, screen, wait seconds, extra args
  xcrun simctl uninstall "$IPAD" $BUNDLE; xcrun simctl install "$IPAD" "$APP"
  xcrun simctl launch "$IPAD" $BUNDLE -screen $2 $ARGS ${@:4}
  sleep $3
  xcrun simctl io "$IPAD" screenshot $OUT/raw/ipad/$1.png
  xcrun simctl terminate "$IPAD" $BUNDLE
  echo "ipad $1"
}
shoot home Menu 20
shoot exercise Exercise 14 -exercise 0
shoot progress Records 10
shoot complete Complete 12
shoot description Description 10 -exercise 0
xcrun simctl shutdown "$IPAD"
echo "Framing…"
python3 Tools/screenshots/frame_ipad.py $OUT/raw $OUT/asc
cp $OUT/raw/watch/*.png $OUT/asc/watch/
} >> $LOG 2>&1
echo "finished $(date)" >> $LOG
open $OUT/asc
echo "Done. Tell Claude. You can close this window."
