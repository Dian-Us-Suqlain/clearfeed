# Phase 0: repo skeleton and privacy

Goal: a public repo that never contains anything personal, even by accident.

## Steps
1. `git init` in `~/Projects/ad-free-social`, branch `main`.
2. **Repo-local git identity:** `git config user.name "Dian-Us-Suqlain"` and `git config user.email "<id>+Dian-Us-Suqlain@users.noreply.github.com"`. I'll look up the numeric id with `gh api user --jq .id`. Your global Gmail is never used in this repo. Recommended: also turn on GitHub's "Block command line pushes that expose my email" (Settings → Emails).
3. `.gitignore`: `*.xcodeproj/`, `Config/Local.xcconfig`, `build/`, `DerivedData/`, `.DS_Store`, `js-tests/node_modules/`, `*.xcuserstate`, `xcuserdata/`.
4. **Signing stays local:**
   - `Config/Base.xcconfig` (committed) sets `PRODUCT_BUNDLE_IDENTIFIER = $(BUNDLE_ID_PREFIX).clearfeed`, `CODE_SIGN_STYLE = Automatic` and `#include? "Local.xcconfig"`.
   - `Config/Local.xcconfig` (gitignored) holds `DEVELOPMENT_TEAM = <your free team id>` and `BUNDLE_ID_PREFIX = <something unique>`. I'll read the team ID from your Xcode account on this Mac; it is never committed.
   - `Local.xcconfig.example` documents both keys with placeholders.
5. `project.yml` for XcodeGen: iOS 17 deployment target, Swift 6, app target + unit test target. `xcodegen generate` makes the project.
6. **`scripts/privacy-check.sh`** fails if tracked files or the staged diff contain:
   - an email address other than `noreply`,
   - a 10-character Apple team ID pattern next to `DEVELOPMENT_TEAM`,
   - a device UDID pattern (`[0-9A-F]{8}-[0-9A-F]{16}` and the 40-hex form),
   - your name, phone/device name, or home path (`/Users/<name>`),
   - cookies/tokens (`sessionid`, `c_user`, `xs=`, `SAPISID`).

   I'll install it as a **git pre-commit hook** too, so it runs automatically.
7. `README.md` (what it is, build-it-yourself steps, "personal use, not affiliated with Meta or Google") and `LICENSE` (MIT, unless you prefer otherwise).
8. Create the GitHub repo **only when you say "commit and push"**: `gh repo create Dian-Us-Suqlain/clearfeed --public --source . --push`. Commits carry no Claude attribution.

## Verification
- `scripts/privacy-check.sh` passes; a planted fake email and UDID in a scratch file make it fail (then deleted).
- `git ls-files` shows no `Local.xcconfig` or `.xcodeproj`.
