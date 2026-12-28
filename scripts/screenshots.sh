#!/bin/bash
# ストア用のスクリーンショットを撮り直す。使い方: scripts/screenshots.sh [シミュレータ名]
set -euo pipefail
cd "$(dirname "$0")/.."
device="${1:-iPhone 17}"
app=dev.akidon.pipawake
raw=AppStore/screenshots/raw

xcrun simctl bootstatus "$device" -b >/dev/null
xcodebuild build -quiet -project PipAwake.xcodeproj -scheme PipAwake \
  -destination "platform=iOS Simulator,name=$device" -derivedDataPath build/dd
xcrun simctl install "$device" build/dd/Build/Products/Debug-iphonesimulator/PipAwake.app
xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged --batteryLevel 100 \
  --cellularMode active --cellularBars 4 --wifiBars 3
trap 'xcrun simctl status_bar "$device" clear' EXIT

# 引数: 出力名 画面 高さ 比率
shoot() {
  xcrun simctl spawn "$device" defaults write "$app" frameHeight -int "$3"
  xcrun simctl spawn "$device" defaults write "$app" frameRatio -float "$4"
  xcrun simctl launch --terminate-running-process "$device" "$app" -screenshot "$2" >/dev/null
  sleep 5
  xcrun simctl io "$device" screenshot "$raw/$1.png" 2>/dev/null
}
shoot 01-display display 40 16
shoot 02-settings settings 40 16
shoot 03-large display 150 2
xcrun simctl terminate "$device" "$app"
xcrun simctl spawn "$device" defaults delete "$app"

swift AppStore/make_screenshots.swift
