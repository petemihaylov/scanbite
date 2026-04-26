Context
ScanBite is a real-time food scanner that helps users make confident dietary decisions by scanning ingredient labels with their camera. The app uses on-device OCR to extract text, parses ingredients, and matches them against allergen/dietary restriction word lists (gluten, lactose, nuts, vegan additives, e-numbers). Users get instant Safe/Warning/Unsafe feedback with highlighted matches.

This is a fresh Xcode project with only boilerplate code. The implementation follows MVVM architecture with strict separation of concerns, component-driven development, offline-first operation, and comprehensive TDD coverage (80%+ target).

Current State:

Fresh SwiftUI project (iOS 26.2 target)
Files: ScanBiteApp.swift (app entry), ContentView.swift (placeholder view)
Empty test targets ready for TDD
No dependencies or external frameworks
Why This Approach:

On-device processing - Privacy, offline capability, instant results
MVVM + @Observable - Modern state management, clean separation, testable
Component-driven - Reusable UI, consistent design system, faster iteration
TDD from start - Write tests first, ensure quality, prevent regressions
