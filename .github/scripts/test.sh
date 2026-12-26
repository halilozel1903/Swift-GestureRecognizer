#!/usr/bin/env bash
# Runs the unit tests, installs the app on a simulator and runs the UI tests in .github/ui-tests against it.
set -euo pipefail
mkdir -p screenshots

# The newest iPhone that is not a foldable.
DEVICE="$(xcrun simctl list devices available -j | python3 -c '
import json, sys
found = [d for r, l in json.load(sys.stdin)["devices"].items() if "iOS" in r for d in l
         if d["name"].startswith("iPhone") and "Duo" not in d["name"]]
print(found[-1]["udid"] if found else "")')"
if [ -z "$DEVICE" ]; then
  RUNTIME="$(xcrun simctl list runtimes available -j | python3 -c '
import json, sys
print([r["identifier"] for r in json.load(sys.stdin)["runtimes"] if r["platform"] == "iOS"][-1])')"
  TYPE="$(xcrun simctl list devicetypes -j | python3 -c '
import json, sys
names = {t["name"]: t["identifier"] for t in json.load(sys.stdin)["devicetypes"]}
print(next(names[n] for n in ("iPhone 17", "iPhone 18", "iPhone 16") if n in names))')"
  DEVICE="$(xcrun simctl create "CI iPhone" "$TYPE" "$RUNTIME")"
fi
xcrun simctl boot "$DEVICE" || true
xcrun simctl bootstatus "$DEVICE" -b > /dev/null
xcrun simctl status_bar "$DEVICE" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3
xcodebuild test -parallel-testing-enabled NO -project GestureRecognizer.xcodeproj -scheme GestureRecognizer -destination "id=$DEVICE" \
  -derivedDataPath build/app CODE_SIGNING_ALLOWED=NO -quiet
xcrun simctl install "$DEVICE" build/app/Build/Products/Debug-iphonesimulator/GestureRecognizer.app

command -v xcodegen > /dev/null || brew install --quiet xcodegen
(cd .github/ui-tests && xcodegen generate --quiet)
if ! TEST_RUNNER_SCREENSHOTS="$PWD/screenshots" xcodebuild test -parallel-testing-enabled NO \
  -test-timeouts-enabled YES -default-test-execution-time-allowance 180 -maximum-test-execution-time-allowance 180 \
  -project .github/ui-tests/UITests.xcodeproj -scheme UITests -destination "id=$DEVICE" \
  -derivedDataPath build/ui-tests CODE_SIGNING_ALLOWED=NO -quiet; then
  xcrun xcresulttool get test-results summary --path build/ui-tests/Logs/Test/*.xcresult | grep -E 'failureText|testName'
  exit 1
fi
