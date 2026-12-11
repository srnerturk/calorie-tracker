#!/usr/bin/env bash
# Full verification: localizations, format, lint, fast domain and data tests, project generation, build and all tests.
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
# Cache under TMPDIR: the default cache folder is not writable inside Claude Code's sandbox.
swiftlint lint --strict --quiet --cache-path "${TMPDIR:-/tmp}/swiftlint-cache"

step "Domain and Data tests (macOS, no simulator)"
(cd Packages/Domain && swift test --quiet)
(cd Packages/Data && swift test --quiet)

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
