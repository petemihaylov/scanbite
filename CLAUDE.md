# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**ScanBite** is a real-time food scanner iOS app that uses on-device OCR to scan ingredient labels and highlight allergens/dietary concerns. Built with SwiftUI 6, Vision framework, AVFoundation, following MVVM architecture.

**Implementation Status:** In Progress (2/12 tasks complete)

## Current Implementation Plan

Executing 12-task plan from `/Users/petemihaylov/.claude/plans/the-app-is-a-spicy-ritchie.md`

**Completed:**
- ✅ Task 1: Design System Foundation (AppColors, AppFonts, AppSpacing, AppAnimations)
- ✅ Task 2: Domain Models (Ingredient, WordGroup, MatchResult, ScanResult)

**In Progress:**
- 🔄 Task 3-12: Core implementation (OCR, Camera, Parser, UI)

**Note:** Per user preference, focusing on core implementation files only, skipping comprehensive test suites for faster iteration.

## Project Structure

```
ScanBite/
├── ScanBite.xcodeproj/          # Xcode project file
├── ScanBite/                    # Main app target
│   ├── App/
│   │   └── ScanBiteApp.swift   # App entry point (@main)
│   ├── DesignSystem/           # ✅ Centralized styling tokens
│   │   ├── Colors/AppColors.swift
│   │   ├── Typography/AppFonts.swift
│   │   ├── Spacing/AppSpacing.swift
│   │   └── Animations/AppAnimations.swift
│   ├── Models/                 # ✅ Domain models
│   │   └── Domain/
│   │       ├── Ingredient.swift
│   │       ├── WordGroup.swift
│   │       ├── MatchResult.swift
│   │       └── ScanResult.swift
│   ├── Features/               # Feature modules (MVVM)
│   │   ├── Scanner/
│   │   └── Results/
│   ├── Components/             # Reusable UI components
│   ├── Services/               # Business logic services
│   │   ├── OCR/
│   │   ├── Camera/
│   │   └── Parsing/
│   ├── Resources/              # Static data, localizations
│   └── Assets.xcassets/
├── ScanBiteTests/              # Unit tests (XCTest)
└── ScanBiteUITests/            # UI tests (XCUITest)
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

## Architecture & Patterns

**MVVM Structure:**
- Models: Immutable structs (all `let` properties)
- ViewModels: `@Observable` classes (not `@StateObject` - uses Swift 6 macro)
- Views: SwiftUI declarative UI with reactive state updates

**Key Principles:**
- On-device processing (Privacy, offline-first)
- Component-driven UI (reusable, consistent design system)
- Protocol-based services (testable, dependency injection)
- Immutability enforced (no mutation, create new objects)

## Implementation Workflow

**Current Phase:** Core implementation (focus on working code, tests optional per user preference)

**Next Steps (Tasks 3-12):**
1. Built-in allergen word groups (JSON data)
2. Ingredient parser service
3. Scan result builder
4. OCR service (Vision framework)
5. Camera service (AVFoundation)
6. Scanner ViewModel
7. UI components (buttons, cards)
8. Scanner view (camera preview)
9. Result view (display scan results)
10. Integration testing

## Development Notes

- **Platform**: iOS 26.2+ with SwiftUI 6
- **Frameworks**: Vision (OCR), AVFoundation (Camera), SwiftData (persistence)
- **License**: MIT
- **Git**: Standard `.gitignore` for Xcode (excludes `xcuserdata/`, build artifacts)

## When Adding New Features

**SwiftUI 6 Best Practices:**
- Use `@Observable` macro for ViewModels (not `@StateObject`)
- Keep views small and composable
- Prefer view composition over complex hierarchies
- Extract reusable components to `Components/` folder
- Use design system tokens (AppColors, AppFonts, AppSpacing)
- Physics-based animations (AppAnimations.bouncy, .smooth, .gentle)
