#!/usr/bin/env bash
# Captures every screen on a booted iOS simulator.
# Usage: scripts/capture_screenshots.sh <simulator-udid>
# The screenshot tour prints "SHOT:<name>" when a screen is ready; this script
# saves docs/screenshots/<name>.png at that moment.
set -euo pipefail

DEVICE="${1:?Pass the simulator UDID (xcrun simctl list devices booted)}"
OUT="docs/screenshots"
mkdir -p "$OUT"

xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
xcrun simctl ui "$DEVICE" appearance light

flutter test integration_test/screenshot_tour_test.dart -d "$DEVICE" 2>&1 |
  while IFS= read -r line; do
    case "$line" in
      *SHOT:*)
        name=$(printf '%s' "$line" | sed -E 's/.*SHOT:([A-Za-z0-9_]+).*/\1/')
        if [[ "$line" == *":DARK"* ]]; then
          xcrun simctl ui "$DEVICE" appearance dark
          sleep 2
          xcrun simctl io "$DEVICE" screenshot "$OUT/$name.png" >/dev/null
          xcrun simctl ui "$DEVICE" appearance light
        else
          xcrun simctl io "$DEVICE" screenshot "$OUT/$name.png" >/dev/null
        fi
        echo "saved $OUT/$name.png"
        ;;
      *"All tests passed"*|*"Some tests failed"*|*"[E]"*) echo "$line" ;;
    esac
  done

xcrun simctl status_bar "$DEVICE" clear
