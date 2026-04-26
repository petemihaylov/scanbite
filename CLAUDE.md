# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ScanBite is an iOS application built with SwiftUI. This is a fresh Xcode project with minimal implementation - currently just a basic ContentView with placeholder UI.

## Project Structure

```
ScanBite/
├── ScanBite.xcodeproj/          # Xcode project file
├── ScanBite/                    # Main app target
│   ├── ScanBiteApp.swift       # App entry point (@main)
│   ├── ContentView.swift       # Root view
│   └── Assets.xcassets/        # Images and color assets
├── ScanBiteTests/               # Unit tests (XCTest)
└── ScanBiteUITests/             # UI tests (XCUITest)
```

## Building and Running

**Open in Xcode:**
```bash
open ScanBite/ScanBite.xcodeproj
```

**Build from command line:**
```bash
xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -configuration Debug
```

**Run unit tests:**
```bash
xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16'
```

**Run specific test:**
```bash
xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanBiteTests/testExample
```

**Run UI tests:**
```bash
xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteUITests
```

## Development Notes

- **Platform**: iOS with SwiftUI
- **Testing Framework**: XCTest for unit tests, XCUITest for UI tests
- **License**: MIT
- **Git**: Standard `.gitignore` for Xcode projects (excludes `xcuserdata/`, build artifacts, etc.)

## When Adding New Features

Since this is a SwiftUI app, follow SwiftUI best practices:
- Keep views small and composable
- Use `@State`, `@Binding`, `@ObservedObject`, `@StateObject`, `@EnvironmentObject` appropriately
- Prefer view composition over complex view hierarchies
- Extract reusable components into separate view files in `ScanBite/ScanBite/`
- Add corresponding test files in `ScanBiteTests/` for business logic
- Add UI test journeys in `ScanBiteUITests/` for critical user flows
