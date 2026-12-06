# Clearfeed

One iPhone app with Instagram, Facebook and YouTube tabs, without the ads.

Clearfeed wraps each site's **official web version** in a `WKWebView` and removes ads (plus, optionally, Reels, Shorts, suggested posts and Meta AI) with its own content rules and scripts. Nothing is proxied, no app is patched, and no data leaves your phone.

> Personal project. Not affiliated with, endorsed by or connected to Meta or Google. Build it yourself for your own use.

## Build and install

Requirements: a Mac with Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`), an iPhone with Developer Mode on, and a (free) Apple ID signed in to Xcode.

```sh
cp Config/Local.xcconfig.example Config/Local.xcconfig   # fill in your team ID and a bundle prefix
scripts/install.sh                                       # builds, installs and launches on the connected iPhone
```

With a free Apple ID the app expires after 7 days; run `scripts/install.sh` again (your logins are kept).

## How it works

See [`docs/specs/unified-app.md`](docs/specs/unified-app.md) and [`docs/implementation/unified-app/`](docs/implementation/unified-app/).

## Contributing / privacy

`scripts/privacy-check.sh` runs before every commit (install it with `ln -s ../../scripts/privacy-check.sh .git/hooks/pre-commit`) and blocks emails, team IDs, device IDs, home paths and session cookies.

## Licence

MIT
