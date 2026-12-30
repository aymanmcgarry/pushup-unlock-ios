#!/bin/bash
# Runs the tests on one simulated phone after another. Used by .github/workflows/check.yml
# Each argument: "kind of phone|iOS version|tests, separated by spaces (empty runs all)"
set -uo pipefail
failed=0
mkdir -p results
build() { xcodebuild "$@" -project PalmsDown.xcodeproj -scheme PalmsDown -derivedDataPath build CODE_SIGNING_ALLOWED=NO; }
build build-for-testing -destination "generic/platform=iOS Simulator" > results/build.log 2>&1
if ! grep -q "TEST BUILD SUCCEEDED" results/build.log; then grep -E "error:" results/build.log | sort -u | head -40; exit 1; fi
python3 tools/words.py --built build || failed=1 # is every sentence translated, and is every language inside?
for plan in "$@"; do
  IFS='|' read -r phone version tests <<< "$plan"
  name=$(echo "$phone-$version" | tr -c 'A-Za-z0-9\n' '-')
  while [ -e "$name.xcresult" ]; do name="$name-again"; done # the same phone more than once keeps every result
  sim="" # Xcode 27 lists one iOS version several times, one of them only for the iPhone Duo, so each is tried
  for runtime in $(xcrun simctl list runtimes --json | python3 -c 'import json, sys
for r in json.load(sys.stdin)["runtimes"]:
    if r.get("isAvailable") and r.get("platform") == "iOS" and (r["version"] + ".").startswith(sys.argv[1].replace("-", ".") + "."): print(r["identifier"])' "$version"); do
    sim=$(xcrun simctl create "$name" "$phone" "$runtime" 2>/dev/null) && break
  done
  [ -n "$sim" ] || { echo "NO PHONE $name"; failed=1; continue; }
  xcrun simctl bootstatus "$sim" -b > /dev/null 2>&1 # wait until the phone has really started
  xcrun simctl status_bar "$sim" override --time 9:41 --batteryState discharging --batteryLevel 100 --cellularMode active --cellularBars 4 --wifiBars 3 2>/dev/null # as in store pictures
  # With the app already on the phone, Apple's test store is there from the first start. Without it, iOS 27 sells nothing.
  xcrun simctl install "$sim" build/Build/Products/Debug-iphonesimulator/PalmsDown.app || { echo "NOT INSTALLED $name"; failed=1; }
  only=(); for t in $tests; do only+=("-only-testing:$t"); done
  # On iOS 27 Apple's test store often isn't there for the app's first start, and is after a restart. So a failed purchase test gets a fresh start, twice at most.
  again=(); [[ "$version" == 27* && ( "$tests" == *PurchaseTests* || "$tests" == *PlanPageTests* ) ]] && again=(-retry-tests-on-failure -test-iterations 3 -test-repetition-relaunch-enabled YES)
  xcodebuild test-without-building -project PalmsDown.xcodeproj -scheme PalmsDown -derivedDataPath build -destination "id=$sim" ${only[@]+"${only[@]}"} ${again[@]+"${again[@]}"} \
    -test-timeouts-enabled YES -default-test-execution-time-allowance 420 -resultBundlePath "$name.xcresult" > "results/$name.log" 2>&1 || failed=1
  echo "== $name"; grep -E "error:|^AUDIT|^FIRST USE|^PLAN PAGE|idle notification not received|Test Case.*(passed|failed)|^\*\*" "results/$name.log" | sort -u | cut -c1-300
  xcrun xcresulttool export attachments --path "$name.xcresult" --output-path "results/$name" > /dev/null 2>&1
  xcrun simctl shutdown "$sim" 2>/dev/null; xcrun simctl delete "$sim"
done
exit $failed
