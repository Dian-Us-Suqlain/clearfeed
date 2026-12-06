# Phase 4: settings screen

## Behaviour (from spec §9.4)
- **Everything is on by default.** Each filter in `FilterCatalog` gets a toggle, grouped per site.
- **Changes apply live**, with no restart or reload: the app calls `cf.update({...})` in each open web view, and `core.js` hides newly enabled categories and un-hides (`data-cf-hidden`) the ones switched off.
- The video-ad toggle (`yt.videoAds`) applies from the **next video**, since the player response is already loaded. The footer says so.

## Screen layout
```
Settings
├── Instagram      Ads ●  Suggested posts ●  Suggested accounts ●  Reels ●  Meta AI ●
├── Facebook       Ads ●  Suggested ●  Reels ●  Meta AI ●
├── YouTube        Video ads ●  Promoted ●  Shorts ●        (only if kept after the spike)
├── Blocked today: IG 12 · FB 31 · YT 4      (total since install below)
├── Debug log      → list of recent hits (time · site · filter · element signature)
├── Reset all filters to on
└── About          version, rules version, link to the GitHub repo
```

## Files
- `Filters/FilterSettings.swift`: an `@Observable` class backed by `UserDefaults`, one key per filter id (`filter.ig.ads`, …). A missing key means **on**, so filters added later default to on too.
- `Settings/SettingsView.swift`: a SwiftUI `Form` built by iterating `FilterCatalog` (no hand-written toggles to fall out of sync).
- `Settings/DebugLogView.swift`: reads the `FilterBridge` ring buffer.

## Verification
- Unit tests: defaults all on; toggling persists across a new `FilterSettings` instance; the catalog and settings keys match 1:1.
- On the iPhone: switch Reels off/on while on the Instagram tab and see them disappear and reappear without a reload.
