# Phase 3: filters

## Filter catalog (single source of truth)
`Filters/FilterCatalog.swift` lists every filter once. Settings, the script builder and the tests all read from it.

| Site | Filter id | What it hides | Default |
|---|---|---|---|
| Instagram | `ig.ads` | Sponsored/Ad posts in feed, ad stories, ads between Reels | on |
| Instagram | `ig.suggestedPosts` | "Suggested for you" posts and blocks | on |
| Instagram | `ig.suggestedAccounts` | "Suggested for you" account carousels | on |
| Instagram | `ig.reels` | Reels tab/entry points and Reels in feed | on |
| Instagram | `ig.metaAI` | Meta AI entry points | on |
| Facebook | `fb.ads` | Sponsored posts, right-column ads, Marketplace ads | on |
| Facebook | `fb.suggested` | "Suggested for you", "People you may know", group suggestions | on |
| Facebook | `fb.reels` | Reels and short-video rows | on |
| Facebook | `fb.metaAI` | Meta AI entry points | on |
| YouTube | `yt.videoAds` | Pre/mid-roll ads (player-response stripping) | on |
| YouTube | `yt.promoted` | Promoted tiles, masthead and banner ads | on |
| YouTube | `yt.shorts` | Shorts shelves and tab | on |

(The YouTube rows apply only if the spike keeps YouTube.)

## Layer 1: `content-rules.json` per site (network + CSS)
- Block known ad/tracking endpoints, e.g. `doubleclick.net`, `googleads.g.doubleclick.net`, `youtube.com/pagead/`, `/api/stats/ads`, `facebook.com/tr/`, and similar.
- Only rules that are **always safe** go here. Rule lists can't be toggled cheaply per filter, so anything optional lives in layer 2.
- Compiled once per app version by `RuleListLoader` through `WKContentRuleListStore` (cached by identifier + version), then attached to that site's configuration.

## Layer 2: scripts (`WKUserScript`)
- `shared/core.js`: a small runtime:
  - `cf.settings` (injected JSON), `cf.update(newSettings)`;
  - `cf.watch(root, handler)` using one `MutationObserver`, throttled with `requestAnimationFrame`;
  - `cf.hide(el, filterId)`, which sets `display:none !important` plus a `data-cf-hidden` attribute, so a filter can be switched off live by un-hiding;
  - `cf.report(filterId, sample)`, which posts to native for the counter and debug log (the sample is the element's tag and class names only, **never text content**, so nothing from your feed is stored).
- `instagram/filter.js`, `facebook/filter.js`: **structural detection, not the visible word "Sponsored"**, because Meta scrambles that label:
  - a post is an ad if it contains a link to the ad-info/"why am I seeing this" flow, an `/ads/` or `l.facebook.com` CTA link with ad parameters, or the obfuscated label pattern (a short run of single-character spans whose *rendered* `innerText`, after removing invisible nodes, equals "Sponsored" or "Ad");
  - `isVisible()` checks computed style, so the padding nodes Meta inserts are ignored;
  - suggested/Reels/Meta AI use header text + link targets (`/reels/`, `/reel/`, `meta.ai`).
- `youtube/prune.js` (document start, main world): wraps `JSON.parse` and `Response.prototype.json`/`fetch` for `/youtubei/v1/player` and `/next`, deleting `adPlacements`, `playerAds`, `adSlots` and `adBreakHeartbeatParams`. It also sets `ytInitialPlayerResponse` through a property trap. Then `youtube/filter.js` handles promoted tiles and Shorts.
- Selectors live in one `SELECTORS` object at the top of each file, so fixing a markup change is a one-line edit.

## Bridge
`FilterBridge` is a `WKScriptMessageHandler` named `cf`. It keeps per-site counters (today and total) and a ring buffer of the last 200 hits (time, site, filter id, element signature) for the debug screen. It lives in memory only and is never written to disk or sent anywhere.

## Verification
- JS fixture tests (phase 5) for every filter id: hidden when on, visible when off.
- On the iPhone: scroll about 50 posts per Meta site and count ads seen before vs after (I'll give you a short checklist).
