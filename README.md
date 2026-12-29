# WagPath

Cute native iOS puppy and dog training app. Working bundle: `com.khalidsaif.puppath`.

The home-screen name is **WagPath**. “Pup Path” is already used on the App Store by a puzzle game, and “PawPath” / “PupSteps” are taken by other dog apps. Change the display name in three synced places only: `project.yml` (`CFBundleDisplayName`), `PupPath/Info.plist`, and `AppBrand.displayName`.

Recommended App Store listing name: `Puppy Training : WagPath`  
Subtitle: `Potty, clicker and tricks`

## Build

This repo uses XcodeGen. On a Mac:

```bash
xcodegen generate
open PupPath.xcodeproj
```

GitHub Actions:

- `.github/workflows/ci.yml` builds for the simulator and runs unit tests. `workflow_dispatch` accepts a `runner` label.
- `.github/workflows/testflight.yml` archives with manual signing and uploads to TestFlight. The provisioning profile name must be exactly `puppath AppStore CI`.

## Placeholders before release

- `RC_API_KEY` in Info.plist is `REPLACE_WITH_REVENUECAT_PUBLIC_KEY`. Until a real `appl_` key is set, the paywall falls back to StoreKit.
- Create products `com.khalidsaif.puppath.pro.weekly`, `.yearly`, and `.lifetime`, entitlement `pro`.
- Publish `docs/` with GitHub Pages so privacy, support, and terms URLs resolve.
- Lessons are written guidance, not videos.

© SQUiDSAiF · squidsaifsupport@gmail.com
