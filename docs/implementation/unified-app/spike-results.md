# Phase 1 spike results (2026-12-06)

Device: iPhone 14 Pro (iOS 18.7), Debug build, free Apple ID.

| # | Check | Result | Evidence |
|---|---|---|---|
| S1 | Instagram login persists | ✅ Pass | Logged in after several reinstalls/relaunches; cookie store kept. A first attempt showed Instagram's "unexpected error"; a later attempt worked. Diagnostics showed all login-page requests returning 200, so nothing in the app blocked it. Likely Instagram's own new-device/rate check. Watch, no fix needed. |
| S2 | Facebook login persists | ✅ Pass | Feed loads logged in (`m.facebook.com`) across relaunches. |
| S3 | Google sign-in inside the YouTube tab | ✅ Pass | Sign-in completed in the WKWebView; no "browser not secure" or `disallowed_useragent` page. |
| S4 | YouTube video-ad stripping | ✅ Pass | Console: `hit youtube yt.videoAds json:adPlacements,playerAds,adSlots,adBreakHeartbeatParams`. YouTube scheduled ads and `prune.js` removed them before the player used them. No ads seen across about 6 videos. |

## Decision
**YouTube stays as the third tab** (spec §9.1). Proceed to phases 2–5.

## Notes for later phases
- Instagram and Facebook ads are visible, as expected: their filters are phase 3.
- `print()` output is buffered under `devicectl --console`; debug lines now go to stderr, and Debug builds also write `Documents/cf-debug.log` (paths and status codes only, never page text or request bodies).
- `shared/diagnostics.js` (Debug only) logs API request paths and status codes plus JS errors. Keep it for selector and login debugging.
- The phone must stay unlocked to (re)launch with a console; the log file avoids needing that.
- Free Apple ID limit of 3 apps: one slot had to be freed (the user removed another sideloaded app).
