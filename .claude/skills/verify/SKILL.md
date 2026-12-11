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
3. `swiftlint lint --strict`: warnings fail too. The cache lives under `$TMPDIR` so it works inside the sandbox.
4. `swift test` in `Packages/Domain` and `Packages/Data`: fast suites on macOS (Data uses an in-memory SwiftData store).
5. `xcodegen generate`: `CalorieTracker.xcodeproj` is generated, never committed.
6. `xcodebuild test -scheme CalorieTracker`: builds the app and runs every target in `schemes.CalorieTracker.test.targets` in `project.yml` (Domain, DataLayer, DesignSystem, Placeholder, Launch, Onboarding, Paywall, PermissionsSetup tests). Add every new test target there.

After pulling a branch that changes `project.yml` or a `Package.swift`, regenerate before building in Xcode (`xcodegen generate`); the `.xcodeproj` is not in git, so a stale one fails with "Build input file cannot be found".

## Fast loops while working

```bash
cd Packages/Domain && swift test --filter FoodEntryTests
# Compile a package for iOS without a simulator:
cd Packages/Features && swift build --build-tests \
  --triple arm64-apple-ios17.0-simulator --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)"
```

## Known environment issues

- Missing tools: `brew bundle` (reads `Brewfile`).
- Inside Claude Code's sandbox, `xcodebuild` and `simctl` cannot reach CoreSimulator, and SwiftPM needs `--disable-sandbox`. Steps 5–6 then have to be run by the user (`! scripts/verify.sh 2>&1`, without `| tail`, which hides all output until the end). Say so in the summary rather than skipping silently. Even `xcodebuild build -destination 'generic/platform=iOS Simulator'` fails there: SwiftPM and the macro plugin server try to open their own sandbox.
- What still works inside the sandbox: steps 1–4 (`swift test --disable-sandbox`), compiling DesignSystem and Features (with their tests) for iOS through the fast loop above (add `--disable-sandbox`), and type-checking the App sources against those builds (`Data` must be built for iOS first the same way):
  ```bash
  SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
  xcrun swiftc -typecheck -swift-version 6 -Xfrontend -disable-sandbox -sdk "$SDK" \
    -target arm64-apple-ios17.0-simulator -D DEBUG \
    -I Packages/Features/.build/out/Products/Debug-iphonesimulator \
    -I Packages/Data/.build/out/Products/Debug-iphonesimulator \
    App/*.swift App/CompositionRoot/*.swift
  ```
  View model and DesignSystem tests then compile but have not run: report them as unrun. Type-check with and without `-D DEBUG -D USE_MOCK_SERVICES` (in zsh, spell the flags out; `$flags` is not word-split).
- The sandbox blocks writing any `.git/config`, so SwiftPM cannot clone remote packages (RevenueCat). Ask the user to run `! cd <repo>/Packages/Data && swift package resolve` once (again after a version change), then build with `--skip-update`. Do not work around it by downloading archives.
- `xcodebuild -quiet` hides test counts. Read them from the newest result bundle; inside the sandbox `xcresulttool` needs a writable home:
  ```bash
  R=$(ls -td ~/Library/Developer/Xcode/DerivedData/CalorieTracker-*/Logs/Test/*.xcresult | head -1)
  mkdir -p "$TMPDIR/home" && HOME="$TMPDIR/home" xcrun xcresulttool get test-results summary --path "$R"
  ```
- On beta simulator runtimes, `IDESchemeActionDeviceRecord … invalidDigitCount` log lines are Xcode noise, not failures.
