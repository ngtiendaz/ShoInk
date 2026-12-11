#!/bin/zsh
# Build cho Simulator rồi chụp từng màn qua tham số DEBUG -MyDaruScreen (App/DebugLaunch.swift).
# Dùng: tools/dev/shoot.sh [screen ...]     Ảnh lưu ở build/shots/<screen>.png
# Đổi máy: SIM="iPhone 17 Pro" tools/dev/shoot.sh
set -e
cd "${0:A:h}/../.."
SIM=${SIM:-"iPhone 17 Pro"}
D=$(xcrun simctl list devices available | grep -F "$SIM (" | head -1 | grep -oE '[0-9A-F-]{36}')
xcrun simctl boot "$D" 2>/dev/null || true
xcodebuild -project MyDaru.xcodeproj -scheme MyDaru -destination "platform=iOS Simulator,id=$D" \
  -derivedDataPath build/dd build CODE_SIGNING_ALLOWED=NO -quiet
xcrun simctl install "$D" build/dd/Build/Products/Debug-iphonesimulator/MyDaru.app
mkdir -p build/shots
screens=($@)
(( ${#screens} )) || screens=(signIn today word writing phrase notebook review sessionComplete journal journalNew journalEntry journalCopy me credits)
for s in $screens; do
  xcrun simctl terminate "$D" Daz.MyDaru >/dev/null 2>&1 || true
  xcrun simctl launch "$D" Daz.MyDaru -MyDaruScreen "$s" >/dev/null
  perl -e 'select(undef,undef,undef,3.5)'
  xcrun simctl io "$D" screenshot --type=png "build/shots/$s.png" >/dev/null 2>&1 && echo "shot $s"
done
