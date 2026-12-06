# Implementation plan: unified ad-free app (iPhone)

Spec: `docs/specs/unified-app.md` (approved 2026-12-06). Status: **plan, waiting for approval**.

Working name: **Clearfeed** (display name and bundle name; easy to change).

## Phases

| # | File | What | Gate |
|---|---|---|---|
| 0 | [00-repo-and-privacy.md](00-repo-and-privacy.md) | Repo skeleton, XcodeGen, local-only signing, privacy guard | — |
| 1 | [01-spike.md](01-spike.md) | Bare 3-tab app on the iPhone: logins + YouTube ad stripping | **Decides whether YouTube stays.** I report the results to you before phase 2. |
| 2 | [02-app-shell.md](02-app-shell.md) | Real tabs, web view lifecycle, navigation, media | — |
| 3 | [03-filters.md](03-filters.md) | Rule lists + per-site filter scripts + message bridge | — |
| 4 | [04-settings.md](04-settings.md) | Settings screen: every filter on by default, switchable per site, live apply | — |
| 5 | [05-testing.md](05-testing.md) | Unit tests, JS fixture tests, device run, weekly reinstall script | test-feature, review-feature |

## Target layout

```
ad-free-social/
├── project.yml                  # XcodeGen spec (the .xcodeproj is generated, not committed)
├── Config/
│   ├── Base.xcconfig            # committed; #include? "Local.xcconfig"
│   └── Local.xcconfig.example   # committed template; real Local.xcconfig is gitignored
├── Clearfeed/
│   ├── App/        ClearfeedApp.swift, RootTabView.swift
│   ├── Sites/      Site.swift (enum: instagram, facebook, youtube; URLs, allowed hosts)
│   ├── Web/        SiteWebView.swift, WebViewStore.swift, NavigationPolicy.swift
│   ├── Filters/    FilterCatalog.swift, FilterSettings.swift, RuleListLoader.swift,
│   │               ScriptBuilder.swift, FilterBridge.swift
│   ├── Settings/   SettingsView.swift, DebugLogView.swift
│   └── Resources/Filters/{shared,instagram,facebook,youtube}/  (*.js, content-rules.json)
├── ClearfeedTests/              # XCTest
├── js-tests/                    # node:test + jsdom, synthetic HTML fixtures
├── scripts/  install.sh, privacy-check.sh
└── docs/
```

## Why these choices (short)
- **XcodeGen.** `project.yml` is readable and diffable. A generated `.xcodeproj` can't leak your team ID into git, and merge conflicts in `project.pbxproj` disappear.
- **Filters as resource files, not Swift strings.** The JS can be tested with Node outside the app. In v1.1, the same files can be fetched remotely without code changes.
- **One `WKWebView` per site, kept alive.** Switching tabs doesn't reload the feed or lose your scroll position.
- **No third-party Swift packages.** WebKit and SwiftUI cover everything, and there's nothing to audit or update.

## Definition of done (v1)
- The app installs on your iPhone with `scripts/install.sh`, and you stay logged in to Instagram and Facebook (and YouTube, if the spike passes) across launches.
- No feed ads in normal scrolling on any kept site. Every filter is on by default and can be switched in Settings without restarting the app.
- Unit + JS tests pass, the test-feature and review-feature reports are written, and `privacy-check.sh` is clean before any push.
