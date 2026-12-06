# Phase 1: spike (prove the risky parts on the real iPhone)

Goal: answer three yes/no questions in about an hour before building anything heavy. The spike code is the start of the real app (`SiteWebView`, `Site`), not thrown away.

## Build
- A `TabView` with three bare `WKWebView`s (`instagram.com`, `facebook.com`, `m.youtube.com`) on a persistent `WKWebsiteDataStore.default()`.
- `applicationNameForUserAgent = "Version/26.0 Mobile/15E148 Safari/604.1"`. This appends to WebKit's real UA, so sites see normal mobile Safari. It is not a fake browser.
- `accounts.google.com` is allowed inside the YouTube tab for this test.
- A minimal YouTube document-start script that strips `adPlacements`, `playerAds` and `adSlots` from `ytInitialPlayerResponse` and from `/youtubei/v1/player` fetch responses, and logs what it stripped to the Xcode console through a message handler.

## Tests (you do the logging in; I never see or type your passwords)
| # | Check | Pass condition |
|---|---|---|
| S1 | Sign in to Instagram in the app, force-quit, reopen | Still logged in |
| S2 | Same for Facebook | Still logged in |
| S3 | Sign in to YouTube (Google account) | Login completes. A "browser not secure" or `disallowed_useragent` page = **fail** |
| S4 | Play 5 videos on YouTube | Console shows ad fields stripped; no pre-roll seen |

## Decision (agreed in spec §9)
- **S3 passes:** YouTube stays as the third tab.
- **S3 fails:** I try **one** documented, non-spoofing route: open the Google sign-in in the same web view through a top-level navigation from youtube.com's own "Sign in" button rather than an OAuth popup. If that also fails, **YouTube is removed** from the app (2 tabs) and stays on Brave. No user-agent spoofing games.
- **S1 or S2 fails:** stop and report to you, since the core of the app depends on them.

I write the results to `docs/implementation/unified-app/spike-results.md` and tell you before starting phase 2.

## Needs from you
- The iPhone connected (cable or same-Wi-Fi pairing) and unlocked, with Developer Mode on.
- Xcode signed in with your free Apple ID (Xcode → Settings → Accounts). On the first install, iOS asks you to trust the developer profile in Settings → General → VPN & Device Management.
