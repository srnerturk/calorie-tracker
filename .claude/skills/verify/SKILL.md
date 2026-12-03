---
name: verify
description: Generate the Xcode project, check localizations, format and lint, then build and run every test on the iOS simulator. Run at the end of every task before calling it done, and whenever project.yml, a Package.swift, or a String Catalog changes.
---

# verify

## Run

```bash
scripts/verify.sh                       # newest available iPhone simulator
SIMULATOR_ID=<udid> scripts/verify.sh   # a specific one (xcrun simctl list devices available)
```

The task is done only when it prints `✔ verify passed`.

## What it runs, in order (stop at the first failure)

1. `python3 scripts/check_localizations.py`: every String Catalog key is translated into every language in `App/Resources/Info.plist` › `CFBundleLocalizations`.
2. `swiftformat --lint .`: fix with `swiftformat .`
3. `swiftlint lint --strict`: warnings fail too.
4. `cd Packages/Domain && swift test`: fast domain suite on macOS.
5. `xcodegen generate`: `CalorieTracker.xcodeproj` is generated, never committed.
6. `xcodebuild test -scheme CalorieTracker`: builds the app and runs `DomainTests`, `DesignSystemTests` and `PlaceholderTests`. Add every new test target to `schemes.CalorieTracker.test.targets` in `project.yml`.

## Fast loops while working

```bash
cd Packages/Domain && swift test --filter FoodEntryTests
# Compile a package for iOS without a simulator:
cd Packages/Features && swift build --build-tests \
  --triple arm64-apple-ios17.0-simulator --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)"
```

## Known environment issues

- Missing tools: `brew bundle` (reads `Brewfile`).
- Inside Claude Code's sandbox, `xcodebuild` and `simctl` cannot reach CoreSimulator, and SwiftPM needs `--disable-sandbox`. Steps 5–6 then have to be run by the user (`! scripts/verify.sh 2>&1`, without `| tail`, which hides all output until the end). Say so in the summary rather than skipping silently.
- `xcodebuild -quiet` hides test counts. Read them from the newest result bundle; inside the sandbox `xcresulttool` needs a writable home:
  ```bash
  R=$(ls -td ~/Library/Developer/Xcode/DerivedData/CalorieTracker-*/Logs/Test/*.xcresult | head -1)
  mkdir -p "$TMPDIR/home" && HOME="$TMPDIR/home" xcrun xcresulttool get test-results summary --path "$R"
  ```
- On beta simulator runtimes, `IDESchemeActionDeviceRecord … invalidDigitCount` log lines are Xcode noise, not failures.
