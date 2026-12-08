# TagForge

Generate hashtags from word combinations — fast, flexible, and synced across your devices.

## Overview

TagForge lets you build word sets and generate all possible hashtag combinations from them. Perfect for content creators who want to maximize hashtag variety without repetitive manual work.

- Build word sets with your keywords
- Generate every combination automatically
- Copy or share the result in one tap
- Syncs across all your devices via iCloud

## Requirements

- iOS 18.0+
- Xcode 27+
- [Tuist](https://tuist.io) 4.219.0 (managed via [mise](https://mise.jdx.dev))

## Getting Started

```bash
make setup  # Install pinned Tuist and packages, then generate App.xcworkspace
make o      # Generate and open the workspace in Xcode
```

`make setup` installs mise via Homebrew if mise is not already on your `PATH`.
Run `make` to list shortcuts. Common commands:

| Command | Action |
|---|---|
| `make ig` | Install dependencies and generate without opening Xcode |
| `make b` | Build the generated workspace for iOS Simulator |
| `make t` | Run tests |
| `make go` | Install dependencies, generate, and build |
| `make ar` | Remove this checkout’s `Tuist/.build`, reinstall, and archive from source with dSYMs |

`make clean` (`make c`) removes only this checkout’s `Tuist/.build`. It leaves shared Tuist and SwiftPM caches, Xcode DerivedData, and other checkouts untouched.

## Architecture

**MVVM** with SwiftData persistence and iCloud sync via CloudKit.

```
Projects/
  App/                    # Main app target (SwiftUI, iOS 18+)
Tuist/
  Package.swift               # SPM deps (Firebase Analytics + Crashlytics)
  ProjectDescriptionHelpers/  # Shared Tuist helpers
```

Firebase requires a `GoogleService-Info.plist` from the Firebase console, placed in `Projects/App/Resources/` (git-ignored). Without it the app runs with Firebase disabled.

| File | Role |
|------|------|
| `TagForgeApp.swift` | App entry; handles splash/sync state |
| `ContentView.swift` | Root view |
| `MainViewModel.swift` | All business logic (`@MainActor ObservableObject`) |
| `WordSetManager.swift` | SwiftData + CloudKit persistence (singleton) |
| `WordSetModel.swift` | Word set model with cascade delete |
| `WordModel.swift` | Individual word with display order |

## Deploy

The project uses [Fastlane](https://fastlane.tools) and GitHub Actions for CI/CD.

Trigger a deploy manually from **Actions → DEPLOY IOS**:

| Input | Description |
|-------|-------------|
| `심사제출` | `true` → submit for App Store review, `false` → TestFlight only |
| `TestFlight 변경사항` | Release notes for TestFlight builds |

### Required Secrets & Variables

| Name | Type |
|------|------|
| `PRODUCT_NAME` | Variable |
| `PACKAGE_NAME` | Secret |
| `IOS_CERT_P12_DATA` | Secret |
| `IOS_CERT_P12_PWD` | Secret |
| `IOS_PROFILE_DATA` | Secret |
| `IOS_API_KEY` | Secret |
| `APPLE_TEAM_ID` | Secret |
| `IOS_KEYCHAIN` | Secret |
| `IOS_KEYCHAIN_PWD` | Secret |
| `PROFILE_NAME` | Secret |

## License

Copyright © 2025 Lee Young-jun. All rights reserved.
