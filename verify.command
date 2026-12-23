#!/bin/zsh
# Double-click in Finder. Formats, analyzes, tests, builds the store versions
# and runs the app in a simulator and an open emulator. Installs no tools.
#   ./verify.command check   stop after the tests
# Log: .backup/verify.log. The last line is DONE or FAILED.
cd "${0:A:h}"
export PATH="$HOME/fvm/default/bin:$HOME/flutter/bin:$HOME/Library/Android/sdk/platform-tools:/opt/homebrew/bin:/usr/local/bin:$PATH"
mkdir -p .backup
LOG=.backup/verify.log
echo "== $(date)" > $LOG
run() {
  echo "\n== $*" | tee -a $LOG
  "$@" 2>&1 | tee -a $LOG
  local code=${pipestatus[1]}
  if [[ $code != 0 ]]; then echo "== FAILED ($code): $*" | tee -a $LOG; exit 1; fi
}

run flutter --version
flutter devices 2>&1 | tee -a $LOG
ls ~/.android/avd 2>/dev/null | tee -a $LOG
if [[ ! -d android || ! -d ios ]]; then
  run flutter create --org com.satyajit --project-name indian_money_calculator --platforms android,ios .
  rm -f test/widget_test.dart
fi
run /usr/bin/python3 tool/native_setup.py
run flutter pub get
run dart format lib test tool integration_test
run flutter analyze
run flutter test
run flutter test --update-goldens tool/screenshots.dart
if [[ $1 == check ]]; then echo "== DONE" | tee -a $LOG; exit; fi

# Flutter checks the bundle with a tool from Android's command-line tools. Where
# those aren't installed it reports a failure, so check the bundle here instead.
echo "\n== flutter build appbundle --release" | tee -a $LOG
AAB=build/app/outputs/bundle/release/app-release.aab
flutter build appbundle --release 2>&1 | tee -a $LOG
if [[ ${pipestatus[1]} != 0 ]]; then
  if [[ ! -d $HOME/Library/Android/sdk/cmdline-tools && $AAB -nt pubspec.lock && $AAB -nt lib ]] &&
     unzip -l $AAB | grep -q 'arm64-v8a/libflutter.so.sym'; then
    echo "== Bundle built and checked here: Android command-line tools are missing" | tee -a $LOG
  else
    echo "== FAILED: flutter build appbundle --release" | tee -a $LOG; exit 1
  fi
fi
run flutter build apk --release --target-platform android-arm64
run flutter build ios --release --no-codesign

# The real app with its real database, on an iPhone simulator.
SIM=$(xcrun simctl list devices available | grep -E '^ +iPhone' | grep -E '\((Booted|Shutdown)\)' | sort -r -k1,1 | grep -m1 -oE '[0-9A-F]{8}-[0-9A-F-]{27}')
if [[ -n $SIM ]]; then
  WAS_OFF=$(xcrun simctl list devices | grep $SIM | grep -c Shutdown)
  xcrun simctl bootstatus $SIM -b 2>&1 | tail -1 | tee -a $LOG
  run flutter test integration_test -d $SIM
  [[ $WAS_OFF == 1 ]] && xcrun simctl shutdown $SIM
else
  echo "== No iPhone simulator found: skipped the on-device test" | tee -a $LOG
fi
# The same on an Android emulator, if one is already open.
EMULATOR=$(adb devices 2>/dev/null | grep -m1 -oE '^emulator-[0-9]+')
if [[ -n $EMULATOR ]]; then
  run flutter test integration_test -d $EMULATOR
  # Only release builds are shrunk, so only they can break this way.
  APP=com.satyajit.indian_money_calculator
  run adb -s $EMULATOR install -r build/app/outputs/flutter-apk/app-release.apk
  run adb -s $EMULATOR shell am start -W -n $APP/.MainActivity
  sleep 8
  adb -s $EMULATOR exec-out screencap -p > .backup/shots/android-release.png
  if [[ -z $(adb -s $EMULATOR shell pidof $APP) ]]; then
    adb -s $EMULATOR logcat -d -b crash -t 60 >> $LOG 2>&1
    echo "== FAILED: the Android release build closed at launch" | tee -a $LOG; exit 1
  fi
  echo "== The Android release build opens and stays open" | tee -a $LOG
else
  echo "== No Android emulator is open: skipped the Android on-device test" | tee -a $LOG
fi
echo "== DONE" | tee -a $LOG
