# Handoff: Ad-free social media on iPhone + MacBook

Original context for this project (Dec 2026). The project has since narrowed to **one unified app** for Instagram, YouTube and Facebook. See `docs/specs/unified-app.md`.

## Goal
Remove ads from Instagram, YouTube, Facebook (and TikTok) for personal use.
- Devices: iPhone and MacBook (no Android).
- Meta's and TikTok's paid ad-free tiers are EU/UK only, so not available here. YouTube Premium is available.

## Ruled out
- Local proxy / MITM: certificate pinning; ads ship inside the same responses as content.
- DNS blockers: ineffective against first-party in-app ads.
- Prebuilt "++" IPAs from download sites: malware and credential risk.

## Tweak route (considered before the unified-app decision)
- Instagram: SCInsta (github.com/SoCuul/SCInsta), local Theos build.
- YouTube: YouTube Plus / YTLite (github.com/dayanch96/YTLite), built with GitHub Actions; YTLitePlus bundle.
- Facebook: Glow (dayanch96), less proven. Mac: "FB – Clean my feeds" userscript (greasyfork 552339).
- TikTok: BHTikTok, unreliable.
- Avoid uYouPlus (discontinued) and uYouEnhanced.
- Needs a decrypted IPA, Sideloadly/AltStore, and re-signing every 7 days on a free Apple ID.

## Fallbacks
- Mac: Firefox/Brave + uBlock Origin, or Safari + uBO Lite / AdGuard.
- iPhone: Brave for YouTube; Safari + AdGuard/uBO Lite for instagram.com and facebook.com; Orion supports full uBO.
- YouTube Premium.

## Unified-app idea (now the chosen direction)
A personal SwiftUI app with WKWebView tabs for instagram.com, facebook.com and youtube.com. Injected JS removes ads and, optionally, Reels/Suggested/Shorts. Low account risk because it uses the official web clients. Needs selector maintenance when the markup changes.
