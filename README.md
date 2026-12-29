# PoppyPup

Cute native iOS puppy and dog training app. Working bundle: `com.khalidsaif.puppath`.

The home-screen name is **PoppyPup** (Arabic: **بوبي بوب**, from InfoPlist.strings). The mascot is Poppy. Change the display name in: `project.yml` (`CFBundleDisplayName`), `PupPath/Info.plist`, `Scripts/write_strings.py` (`app.name` + InfoPlist), then run the script.

App Store name: `PoppyPup : Puppy Training` (ASC app 6853829312)  
Subtitle: `30-Day Plan, Potty & Clicker`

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

- RevenueCat project "PoppyPup : Puppy Training" (proj7f3706ed), public key set in Info.plist RC_API_KEY.
- Create products `com.khalidsaif.puppath.pro.weekly`, `.yearly`, and `.lifetime`, entitlement `pro`.
- Publish `docs/` with GitHub Pages so privacy, support, and terms URLs resolve.
- Lessons are written guidance, not videos.

© SQUiDSAiF · squidsaifsupport@gmail.com
