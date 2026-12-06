# Spec / feasibility: one ad-free app for Instagram, YouTube and Facebook

Status: **approved** · Date: 2026-12-06 · Plan: `docs/implementation/unified-app/`

## 1. The problem

You want one app on the iPhone (and ideally the MacBook) that holds Instagram, YouTube and Facebook, without ads.

Meta's official ad-free tier exists only in the EU/UK, so it isn't available here. The official apps are closed, they pin their certificates, and they serve ads in the same responses as real posts. So the official apps cannot be merged or filtered from outside without a jailbreak.

## 2. What "one app" can actually mean

| Option | What it is | Verdict |
|---|---|---|
| A. Merge the official apps (tweaks) | SCInsta + YouTube Plus + Glow injected into the three official IPAs | **Not one app.** These are three separate patched apps, each needing a decrypted IPA, re-signing every 7 days, and carrying a Meta account-ban risk. They can't be combined into one binary. |
| B. **Own app wrapping the web versions** | SwiftUI app with three tabs, each a `WKWebView` on instagram.com / facebook.com / m.youtube.com, with our own blocking rules and scripts | **Recommended.** It's the only way to get a true single app. Built from our own source, it needs no decrypted IPAs and gives the lowest account risk. |
| C. Existing commercial wrapper | e.g. Friendly Social Browser (App Store) | Already exists, but closed source and ad-supported/paid, and you have no control over the filters. Useful as proof that the idea works on the App Store. |

The rest of this spec covers **Option B**.

## 3. How Option B blocks ads (the mechanism)

WKWebView does **not** pick up Safari content blockers or extensions. Everything has to be built into the app. Two WebKit tools do the work:

1. **`WKContentRuleList`** (network and CSS layer). These are compiled JSON rules, the same format as Safari content blockers. They block requests to known ad and tracking URLs and hide elements with CSS. The rules are fast and run before page scripts, but they only match URLs and CSS selectors and can't reason about content. There is a limit of about 50k rules per list.
2. **`WKUserScript`** (logic layer). This is our own JavaScript, injected at document start or end, per site:
   - **Facebook / Instagram:** a `MutationObserver` watches the feed and removes posts identified as ads. Selectors are kept in one per-site rule file that we can update without changing the app code.
   - **YouTube:** at document start, wrap `JSON.parse` / `fetch` so ad fields (`adPlacements`, `playerAds`, `adSlots`) are stripped from the player response before the player schedules ads. This is the same technique uBlock Origin's `json-prune` scriptlets and the AdPrune extension use. CSS also hides promoted tiles and banners.
3. **Native message bridge** (`WKScriptMessageHandler`). Scripts report "removed N ads" back to the app for an in-app counter and debug log. This works around the fact that rule lists give no feedback.

Optional per-site toggles (the "distraction" filters): hide Reels, Suggested posts, Shorts, Meta AI, and comments.

## 4. Feasibility by site

| Site | Ads removable? | Main risk | Confidence |
|---|---|---|---|
| **Facebook** (m.facebook.com or www) | Yes, feed ads, mostly | Meta deliberately scrambles the "Sponsored" label: per-letter spans, random order, invisible padding nodes. uBlock Origin **stopped maintaining its Facebook filters in Aug 2026** because of this cat-and-mouse. We would own that maintenance. Detection should use structure (ad post containers, the "why am I seeing this ad" menu, links to `/ads/about`), not the visible text. | Medium |
| **Instagram** (instagram.com) | Yes, feed and story ads, mostly | Same obfuscation family. Meta is testing a change from "Sponsored" to an "Ad" label. Web Instagram is also more limited than the app (DMs and Reels are weaker, and there's no upload from the web on some flows). | Medium |
| **YouTube** (m.youtube.com) | Video ads: **yes today, partially at risk.** Promoted tiles: yes. | (1) **Server-side ad insertion (SSAI):** YouTube is testing ads stitched into the video stream itself, which nothing client-side can strip. If it rolls out widely, video ads in a WebView come back. (2) **Google sign-in:** Google's policy blocks sign-in inside embedded WKWebViews ("This browser or app may not be secure" / `disallowed_useragent`), and user-agent spoofing is reported not to work reliably. | Medium-low for logged-in, medium for logged-out |
| **TikTok** | Out of scope | The web app is weak and its feed is app-first. | — |

### The YouTube login problem in detail
- A logged-out YouTube works fine in a WebView, but you lose subscriptions, history and recommendations tied to your account.
- `ASWebAuthenticationSession` (Apple's supported login sheet) **does not share cookies with WKWebView**, so logging in there does not log the WebView in.
- **This must be tested first (a spike, ~1 hour)** before we commit. If Google login fails, the options are: (a) YouTube logged out, (b) YouTube tab logged out plus a local "subscriptions" list we keep in the app, (c) YouTube stays on Brave or YouTube Premium and the app covers only Meta.

## 5. Platforms and distribution

- **iPhone (main target):** SwiftUI, iOS 17+, built and installed from Xcode to your connected iPhone.
  - Free Apple ID: the app expires after **7 days** and you rebuild from Xcode. Since it's **one app**, it uses only 1 of the 3 free sideload slots (this is better than the tweak route).
  - Paid developer account ($99/yr): 1-year signing, and TestFlight for yourself.
  - **App Store is not realistic.** Apple rejects apps that repackage other companies' sites (guideline 4.2 / 5.2.2). This is a personal build.
- **MacBook:** the same SwiftUI code compiles as a native macOS app (multiplatform target), sharing the same scripts. **However**, on the Mac, Firefox/Brave + full uBlock Origin is already stronger than anything we would build. Recommendation: **iPhone first**, and treat the Mac target as an optional phase 2.

## 6. Features (proposed v1)

1. Three tabs: Instagram, Facebook, YouTube. Each has its own `WKWebView` with persistent cookies, so you stay logged in.
2. Ad blocking per site (§3), with an "ads removed" counter.
3. Toggles per site: hide Reels/Shorts, hide Suggested posts, hide Meta AI.
4. Rules shipped as bundled JSON + JS files. **v1.1 option:** the app downloads updated rules from a GitHub repo/gist you own, so a selector fix doesn't need an Xcode rebuild. On a free Apple ID you rebuild weekly anyway, so this matters less until you have a paid account.
5. Basics: pull-to-refresh, back gesture, external links open in Safari, video full screen, picture-in-picture where WebKit allows it.
6. A debug screen: last N removed elements and which rule hit them. This makes fixing a broken selector a quick job.

**Out of v1:** push notifications (web push to a WKWebView app isn't available), TikTok, multiple accounts.

## 7. Risks

| Risk | Impact | Mitigation |
|---|---|---|
| Meta changes its markup | Ads reappear until the rules are fixed | Structural detection, debug screen, remote rules (v1.1) |
| YouTube SSAI rollout | Video ads return | Nothing client-side can fix it; fall back to YouTube Premium for video |
| Google blocks the WebView login | YouTube logged out only | Spike first (§4) |
| Account action from Meta/Google | Low: it's their own web client with a normal Safari user agent. Ad blocking is still against their ToS. | Don't spoof odd user agents; don't automate actions |
| 7-day expiry (free Apple ID) | Weekly rebuild | One `xcodebuild` + install command; paid account later if annoying |
| No notifications | You may miss DMs | Keep the official apps installed with notifications on, or accept this |

## 8. What I'll build it with

- Swift 6 / SwiftUI, a `UIViewRepresentable` wrapper around `WKWebView`, one shared `WKProcessPool` and persistent `WKWebsiteDataStore.default()`.
- Rules: `Rules/<site>/content-rules.json` + `Rules/<site>/filter.js`, compiled through `WKContentRuleListStore` at launch.
- Tests: unit tests for rule compilation, plus JS tests that run `filter.js` against saved HTML snapshots of each feed (so we catch regressions without logging in), plus a manual check on your iPhone.

## 9. Decisions (approved 2026-12-06)

1. **YouTube login:** if Google sign-in can't work inside the app, YouTube is **dropped from the app** and stays on Brave. The spike decides this.
2. **Platforms:** **iPhone only** for v1. The Mac comes after the iPhone app is tested.
3. **Apple account:** **free Apple ID** (rebuild every 7 days, so a one-command install script).
4. **Filters:** **every filter on by default**, with an in-app **Settings** screen where each one can be turned off or on per site.
5. **Git:** a **new public personal GitHub repo**. Nothing personal may be published: no Apple team ID, device UDID, personal bundle ID, email or real feed content.

## 10. Proposed next step after approval

The implementation plan (`docs/implementation/unified-app/`) would start with a **spike**: a bare three-tab app on your iPhone to prove (a) Google/YouTube login, (b) Meta login persists, (c) the YouTube player-response stripping still works. Only then come the full filters.

## Sources
- Google, embedded webview OAuth block: https://developers.googleblog.com/en/upcoming-security-changes-to-googles-oauth-20-authorization-endpoint-in-embedded-webviews/
- Google, "sign in with a supported browser": https://support.google.com/accounts/answer/7675428
- Apple, WKContentRuleList: https://developer.apple.com/documentation/webkit/wkcontentrulelist
- AdGuard, YouTube ads in Safari: https://adguard.com/en/blog/youtube-ads-in-safari-explained.html
- AdGuard, YouTube SSAI: https://adguard.com/en/blog/youtube-server-side-ad-insertion.html
- uBlock Origin dropping Facebook filters (Aug 2026): https://www.shopifreaks.com/?p=21917
- Facebook label obfuscation: https://engineered.at/articles/how-facebook-avoids-ad-blockers
- Meta "Sponsored" → "Ad" label test: https://www.emarketer.com/content/meta-s-ad-disclosure-update-could-trigger-new-regulatory-pressure
- AdPrune (player-response stripping, MIT): https://addons.mozilla.org/en-US/firefox/addon/adprune/
- Friendly Social Browser (existing wrapper): https://apps.apple.com/pg/app/id400169658
- wBlock (open-source Safari blocker, reference for rules): https://github.com/0xCUB3/wBlock
