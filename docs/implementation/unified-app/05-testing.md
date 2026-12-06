# Phase 5: tests, device run, weekly reinstall

## Automated
1. **XCTest** (`ClearfeedTests`), run with `xcodebuild test` on an existing simulator (never a new one):
   - every `content-rules.json` compiles through `WKContentRuleListStore`;
   - `ScriptBuilder` output contains valid settings JSON for every catalog id;
   - `FilterSettings` defaults and persistence; `NavigationPolicy` URL table.
2. **JS tests** (`js-tests/`, `node --test`, `jsdom` as the only dev dependency):
   - **Synthetic fixtures only.** Hand-written HTML that mimics each site's *structure* (including the scrambled-letter "Sponsored" label and invisible padding nodes). **No saved copies of your real feed**, since those would contain other people's names and posts and must never reach a public repo.
   - For each filter id: target hidden when on, restored when switched off live, normal posts untouched (no false positives).
   - YouTube prune: a sample player response JSON with ad fields comes out without them, and the rest is unchanged.
3. `scripts/privacy-check.sh` runs as part of the test run.

All of this runs through the **test-feature** skill, which writes the test report, then the **review-feature** skill.

## On the iPhone
- `scripts/install.sh`: `xcodegen generate` → `xcodebuild` (Release, signing from `Local.xcconfig`) → `xcrun devicectl device install app` → launch. It finds the connected iPhone automatically (no UDID in the script).
- With the free Apple ID, **rerun `scripts/install.sh` every 7 days** (the app stops opening when the profile expires; your logins survive a reinstall because the bundle ID stays the same).
- The device check from test-feature: launch, open each tab, watch for crashes in the device log.

## Hand-over checklist for you (step 6)
- Log in to each site; scroll about 50 posts on Instagram and Facebook; note any ad that slipped through (a screenshot of the debug log helps me fix it).
- Toggle each setting once.
- YouTube (if kept): play 5 videos.
