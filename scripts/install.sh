#!/usr/bin/env bash
# Build Clearfeed and install it on the connected iPhone.
# Free Apple ID: rerun every 7 days. Usage: scripts/install.sh [--debug] [--console]
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG=Release; CONSOLE=0
for arg in "$@"; do
  case "$arg" in
    --debug) CONFIG=Debug ;;
    --console) CONSOLE=1 ;;
    *) echo "unknown option: $arg"; exit 2 ;;
  esac
done

[ -f Config/Local.xcconfig ] || { echo "Missing Config/Local.xcconfig (see Config/Local.xcconfig.example)"; exit 1; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
xcrun devicectl list devices --json-output "$tmp/devices.json" >/dev/null
DEVICE=$(python3 -I - "$tmp/devices.json" <<'PY'
import json, sys
devs = json.load(open(sys.argv[1]))["result"]["devices"]
for d in devs:
    hw = d.get("hardwareProperties", {})
    if hw.get("reality") == "physical" and hw.get("platform") == "iOS" \
       and d.get("connectionProperties", {}).get("pairingState") == "paired":
        print(hw["udid"]); break
PY
)
[ -n "$DEVICE" ] || { echo "No paired iPhone found. Connect and unlock it."; exit 1; }

xcodegen generate --quiet
xcodebuild -project Clearfeed.xcodeproj -scheme Clearfeed -configuration "$CONFIG" \
  -destination "id=$DEVICE" -derivedDataPath build -allowProvisioningUpdates \
  build -quiet

APP="build/Build/Products/$CONFIG-iphoneos/Clearfeed.app"
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")
xcrun devicectl device install app --device "$DEVICE" "$APP" >/dev/null
echo "Installed Clearfeed ($CONFIG)."

if [ $CONSOLE -eq 1 ]; then
  xcrun devicectl device process launch --device "$DEVICE" --terminate-existing --console "$BUNDLE_ID"
else
  xcrun devicectl device process launch --device "$DEVICE" --terminate-existing "$BUNDLE_ID" >/dev/null
  echo "Launched."
fi
