#!/usr/bin/env bash
# Full verification: localizations, format, lint, fast domain tests, project generation, build and all tests.
# Usage: scripts/verify.sh            (picks the newest available iPhone simulator)
#        SIMULATOR_ID=<udid> scripts/verify.sh
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n▶ %s\n' "$1"; }

step "Localizations (every key in every supported language)"
python3 scripts/check_localizations.py

step "SwiftFormat"
swiftformat --lint . --quiet

step "SwiftLint"
swiftlint lint --strict --quiet

step "Domain tests (macOS, no simulator)"
(cd Packages/Domain && swift test --quiet)

step "Generate Xcode project"
xcodegen generate --quiet

if [[ -z "${SIMULATOR_ID:-}" ]]; then
    SIMULATOR_ID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
print(next(d["udid"] for runtime, ds in sorted(devices.items(), reverse=True)
           if ".iOS-" in runtime for d in ds if d["name"].startswith("iPhone")))')
fi
echo "Simulator: $SIMULATOR_ID"

step "Build and test (all packages + app)"
xcodebuild test \
    -project CalorieTracker.xcodeproj \
    -scheme CalorieTracker \
    -destination "platform=iOS Simulator,id=$SIMULATOR_ID" \
    -quiet

printf '\n✔ verify passed\n'
