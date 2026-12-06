# Phase 2: app shell

## Files
- `Sites/Site.swift`: an `enum Site: String, CaseIterable` holding each site's home URL, tab title, SF Symbol, and the **allowed hosts** that stay in-app:
  - Instagram: `instagram.com`, `cdninstagram.com`, `facebook.com` (login handoff)
  - Facebook: `facebook.com`, `fbcdn.net`, `messenger.com`
  - YouTube: `youtube.com`, `googlevideo.com`, `accounts.google.com`
- `Web/WebViewStore.swift`: an `@Observable` store that creates **one `WKWebView` per site, once**, all sharing one configuration base (data store, process pool). The views survive tab switches, so the feed and scroll position stay.
- `Web/SiteWebView.swift`: a `UIViewRepresentable` that hosts the store's view, plus pull-to-refresh (`UIRefreshControl`) and back/forward swipe gestures.
- `Web/NavigationPolicy.swift`: a `WKNavigationDelegate` / `WKUIDelegate`:
  - links to hosts outside the allowed list open in **Safari** (`UIApplication.open`);
  - `target=_blank` / `window.open` loads in the same view if allowed, otherwise opens in Safari;
  - `mailto:`, `tel:` and app links are handed to iOS.
- `App/RootTabView.swift`: a `TabView` with the site tabs + a **Settings** tab. Tapping the active tab again scrolls to the top or reloads home (like the native apps).

## Media
- `allowsInlineMediaPlayback = true`, `allowsPictureInPictureMediaPlayback = true`, `mediaTypesRequiringUserActionForPlayback = .all` (no autoplay surprises).
- Audio session `.playback`, so video sound plays with the silent switch on. Background audio is **not** in v1, because it needs a background mode and a separate check.

## Verification
- Manual on the iPhone: switching tabs keeps your place; external links open in Safari; video plays inline and goes full screen.
- Unit test: `NavigationPolicy` decisions for a table of URLs (allowed host → `.allow`, other host → open externally).
