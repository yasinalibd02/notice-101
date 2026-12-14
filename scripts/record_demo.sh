#!/usr/bin/env bash
# Records the ~30-second demo on a booted iOS simulator.
# Usage: scripts/record_demo.sh <simulator-udid>
# The recording tour prints REC:START / REC:STOP, so the build and install
# time is not part of the video.
set -euo pipefail

DEVICE="${1:?Pass the simulator UDID (xcrun simctl list devices booted)}"
OUT="docs/screenshots/recording.mp4"
mkdir -p "$(dirname "$OUT")"

xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged \
  --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4
xcrun simctl ui "$DEVICE" appearance light
rm -f "$OUT"

RECORDER=""
flutter test integration_test/recording_tour_test.dart -d "$DEVICE" 2>&1 |
  while IFS= read -r line; do
    case "$line" in
      *REC:START*)
        xcrun simctl io "$DEVICE" recordVideo --codec h264 --force "$OUT" &
        RECORDER=$!
        echo "recording…"
        ;;
      *REC:STOP*)
        if [[ -n "$RECORDER" ]]; then
          kill -INT "$RECORDER"
          wait "$RECORDER" || true
        fi
        echo "saved $OUT"
        ;;
      *"All tests passed"*|*"Some tests failed"*|*"[E]"*) echo "$line" ;;
    esac
  done

xcrun simctl status_bar "$DEVICE" clear
