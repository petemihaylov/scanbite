# ScanBite Food Scanner Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Transform fresh iOS project into production-ready food scanner app that performs real-time OCR on ingredient labels and highlights dietary concerns

**Architecture:** MVVM pattern with SwiftUI 6, on-device Vision OCR, protocol-based services, SwiftData persistence, component-driven UI

**Tech Stack:** SwiftUI 6, Vision Framework, AVFoundation, SwiftData, @Observable macro, XCTest

---

## Context

ScanBite is a real-time food scanner that helps users make confident dietary decisions by scanning ingredient labels with their camera. The app uses on-device OCR to extract text, parses ingredients, and matches them against allergen/dietary restriction word lists (gluten, lactose, nuts, vegan additives, e-numbers). Users get instant Safe/Warning/Unsafe feedback with highlighted matches.

This is a fresh Xcode project with only boilerplate code. The implementation follows MVVM architecture with strict separation of concerns, component-driven development, offline-first operation, and comprehensive TDD coverage (80%+ target).

**Current State:**
- Fresh SwiftUI project (iOS 26.2 target)
- Files: ScanBiteApp.swift (app entry), ContentView.swift (placeholder view)
- Empty test targets ready for TDD
- No dependencies or external frameworks

**Why This Approach:**
- **On-device processing** - Privacy, offline capability, instant results
- **MVVM + @Observable** - Modern state management, clean separation, testable
- **Component-driven** - Reusable UI, consistent design system, faster iteration
- **TDD from start** - Write tests first, ensure quality, prevent regressions

---

## Critical Files Overview

**Core Services:**
- `Services/OCR/OCRService.swift` - Vision framework text recognition
- `Services/Parsing/IngredientParser.swift` - Text → structured ingredients + matching
- `Services/Camera/CameraService.swift` - AVFoundation camera handling

**Key ViewModels:**
- `Features/Scanner/ViewModels/ScannerViewModel.swift` - Main scanning orchestration
- `Features/Results/ViewModels/ResultViewModel.swift` - Result display logic

**Domain Models:**
- `Models/Domain/ScanResult.swift` - Core data structure (ingredients, matches, status)
- `Models/Domain/WordGroup.swift` - Allergen/dietary restriction lists

**Main Views:**
- `Features/Scanner/Views/ScannerView.swift` - Camera preview + scan trigger
- `Features/Results/Views/ResultView.swift` - Scan results display

---

## Task 1: Design System Foundation

**Goal:** Establish centralized styling and spacing tokens that all UI will reference

**Files:**
- Create: `ScanBite/ScanBite/DesignSystem/Colors/AppColors.swift`
- Create: `ScanBite/ScanBite/DesignSystem/Typography/AppFonts.swift`
- Create: `ScanBite/ScanBite/DesignSystem/Spacing/AppSpacing.swift`
- Create: `ScanBite/ScanBite/DesignSystem/Animations/AppAnimations.swift`

- [ ] **Step 1: Create AppColors with semantic tokens**

```swift
// ScanBite/ScanBite/DesignSystem/Colors/AppColors.swift
import SwiftUI

struct AppColors {
    // Primary brand colors
    static let primary = Color.blue
    static let secondary = Color.gray
    
    // Semantic status colors
    static let success = Color.green
    static let warning = Color.orange
    static let danger = Color.red
    
    // Neutral scale
    static let background = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let tertiaryBackground = Color(.tertiarySystemBackground)
    
    // Text colors
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    
    // Border and divider
    static let border = Color(.separator)
}
```

- [ ] **Step 2: Create AppFonts with type scale**

```swift
// ScanBite/ScanBite/DesignSystem/Typography/AppFonts.swift
import SwiftUI

struct AppFonts {
    static let largeTitle = Font.system(size: 34, weight: .bold)
    static let title = Font.system(size: 28, weight: .bold)
    static let title2 = Font.system(size: 22, weight: .bold)
    static let headline = Font.system(size: 17, weight: .semibold)
    static let body = Font.system(size: 17, weight: .regular)
    static let callout = Font.system(size: 16, weight: .regular)
    static let subheadline = Font.system(size: 15, weight: .regular)
    static let footnote = Font.system(size: 13, weight: .regular)
    static let caption = Font.system(size: 12, weight: .regular)
    static let caption2 = Font.system(size: 11, weight: .regular)
}
```

- [ ] **Step 3: Create AppSpacing with consistent scale**

```swift
// ScanBite/ScanBite/DesignSystem/Spacing/AppSpacing.swift
import CoreGraphics

struct AppSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

struct AppCornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let extraLarge: CGFloat = 24
}
```

- [ ] **Step 4: Create AppAnimations with SwiftUI 6 spring presets**

```swift
// ScanBite/ScanBite/DesignSystem/Animations/AppAnimations.swift
import SwiftUI

struct AppAnimations {
    // Physics-based spring animations
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.6)
    static let smooth = Animation.spring(response: 0.6, dampingFraction: 0.8)
    static let gentle = Animation.spring(response: 0.7, dampingFraction: 0.9)
    
    // Durations for non-spring animations
    static let quick: Double = 0.2
    static let normal: Double = 0.3
    static let slow: Double = 0.5
}
```

- [ ] **Step 5: Verify design system compiles**

Run: `xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build`
Expected: Build succeeds with no errors

- [ ] **Step 6: Commit design system**

```bash
git add ScanBite/ScanBite/DesignSystem/
git commit -m "feat: add design system foundation (colors, fonts, spacing, animations)"
```

---

## Task 2: Domain Models - Core Data Structures

**Goal:** Define immutable domain models representing ingredients, word groups, matches, and scan results

**Files:**
- Create: `ScanBite/ScanBite/Models/Domain/Ingredient.swift`
- Create: `ScanBite/ScanBite/Models/Domain/WordGroup.swift`
- Create: `ScanBite/ScanBite/Models/Domain/MatchResult.swift`
- Create: `ScanBite/ScanBite/Models/Domain/ScanResult.swift`
- Test: `ScanBite/ScanBiteTests/Models/ScanResultTests.swift`

- [ ] **Step 1: Write failing test for Ingredient model**

```swift
// ScanBite/ScanBiteTests/Models/IngredientTests.swift
import XCTest
@testable import ScanBite

final class IngredientTests: XCTestCase {
    func testIngredientCreation() {
        let ingredient = Ingredient(
            id: UUID(),
            name: "Wheat Flour",
            normalizedName: "wheat flour",
            position: 0
        )
        
        XCTAssertEqual(ingredient.name, "Wheat Flour")
        XCTAssertEqual(ingredient.normalizedName, "wheat flour")
        XCTAssertEqual(ingredient.position, 0)
    }
    
    func testIngredientEquality() {
        let id = UUID()
        let ingredient1 = Ingredient(id: id, name: "Sugar", normalizedName: "sugar", position: 1)
        let ingredient2 = Ingredient(id: id, name: "Sugar", normalizedName: "sugar", position: 1)
        
        XCTAssertEqual(ingredient1, ingredient2)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/IngredientTests`
Expected: FAIL with "Use of unresolved identifier 'Ingredient'"

- [ ] **Step 3: Implement Ingredient model**

```swift
// ScanBite/ScanBite/Models/Domain/Ingredient.swift
import Foundation

struct Ingredient: Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let normalizedName: String
    let position: Int
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/IngredientTests`
Expected: PASS

- [ ] **Step 5: Write failing test for WordGroup model**

```swift
// ScanBite/ScanBiteTests/Models/WordGroupTests.swift
import XCTest
@testable import ScanBite

final class WordGroupTests: XCTestCase {
    func testWordGroupCreation() {
        let wordGroup = WordGroup(
            id: UUID(),
            name: "Gluten",
            keywords: ["wheat", "barley", "rye"],
            isBuiltIn: true,
            severity: .unsafe,
            createdAt: Date()
        )
        
        XCTAssertEqual(wordGroup.name, "Gluten")
        XCTAssertEqual(wordGroup.keywords.count, 3)
        XCTAssertTrue(wordGroup.isBuiltIn)
        XCTAssertEqual(wordGroup.severity, .unsafe)
    }
    
    func testWordGroupCodable() throws {
        let wordGroup = WordGroup(
            id: UUID(),
            name: "Lactose",
            keywords: ["milk", "cream", "lactose"],
            isBuiltIn: false,
            severity: .warning,
            createdAt: Date()
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(wordGroup)
        
        let decoder = JSONDecoder()
        let decoded = try decoder.decode(WordGroup.self, from: data)
        
        XCTAssertEqual(wordGroup.name, decoded.name)
        XCTAssertEqual(wordGroup.keywords, decoded.keywords)
    }
}
```

- [ ] **Step 6: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/WordGroupTests`
Expected: FAIL

- [ ] **Step 7: Implement WordGroup model**

```swift
// ScanBite/ScanBite/Models/Domain/WordGroup.swift
import Foundation

struct WordGroup: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let keywords: [String]
    let isBuiltIn: Bool
    let severity: Severity
    let createdAt: Date
    
    enum Severity: String, Codable {
        case safe
        case warning
        case unsafe
    }
}
```

- [ ] **Step 8: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/WordGroupTests`
Expected: PASS

- [ ] **Step 9: Implement MatchResult model**

```swift
// ScanBite/ScanBite/Models/Domain/MatchResult.swift
import Foundation

struct MatchResult: Identifiable, Equatable {
    let id: UUID
    let ingredient: Ingredient
    let matchedKeyword: String
    let wordGroup: WordGroup
    
    var severity: WordGroup.Severity {
        wordGroup.severity
    }
}
```

- [ ] **Step 10: Write failing test for ScanResult model**

```swift
// ScanBite/ScanBiteTests/Models/ScanResultTests.swift
import XCTest
@testable import ScanBite

final class ScanResultTests: XCTestCase {
    func testScanResultStatusSafe() {
        let ingredients = [
            Ingredient(id: UUID(), name: "Water", normalizedName: "water", position: 0),
            Ingredient(id: UUID(), name: "Salt", normalizedName: "salt", position: 1)
        ]
        
        let result = ScanResult(
            id: UUID(),
            rawText: "Water, Salt",
            ingredients: ingredients,
            matches: [],
            overallStatus: .safe,
            scannedAt: Date()
        )
        
        XCTAssertEqual(result.overallStatus, .safe)
        XCTAssertEqual(result.ingredients.count, 2)
        XCTAssertEqual(result.matches.count, 0)
    }
    
    func testScanResultStatusWarning() {
        let ingredient = Ingredient(id: UUID(), name: "Milk", normalizedName: "milk", position: 0)
        let wordGroup = WordGroup(
            id: UUID(),
            name: "Lactose",
            keywords: ["milk"],
            isBuiltIn: true,
            severity: .warning,
            createdAt: Date()
        )
        let match = MatchResult(
            id: UUID(),
            ingredient: ingredient,
            matchedKeyword: "milk",
            wordGroup: wordGroup
        )
        
        let result = ScanResult(
            id: UUID(),
            rawText: "Milk, Water",
            ingredients: [ingredient],
            matches: [match],
            overallStatus: .warning(count: 1),
            scannedAt: Date()
        )
        
        if case .warning(let count) = result.overallStatus {
            XCTAssertEqual(count, 1)
        } else {
            XCTFail("Expected warning status")
        }
    }
    
    func testScanResultStatusUnsafe() {
        let ingredient = Ingredient(id: UUID(), name: "Peanuts", normalizedName: "peanuts", position: 0)
        let wordGroup = WordGroup(
            id: UUID(),
            name: "Nuts",
            keywords: ["peanuts"],
            isBuiltIn: true,
            severity: .unsafe,
            createdAt: Date()
        )
        let match = MatchResult(
            id: UUID(),
            ingredient: ingredient,
            matchedKeyword: "peanuts",
            wordGroup: wordGroup
        )
        
        let result = ScanResult(
            id: UUID(),
            rawText: "Peanuts, Salt",
            ingredients: [ingredient],
            matches: [match],
            overallStatus: .unsafe(count: 1),
            scannedAt: Date()
        )
        
        if case .unsafe(let count) = result.overallStatus {
            XCTAssertEqual(count, 1)
        } else {
            XCTFail("Expected unsafe status")
        }
    }
}
```

- [ ] **Step 11: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanResultTests`
Expected: FAIL

- [ ] **Step 12: Implement ScanResult model**

```swift
// ScanBite/ScanBite/Models/Domain/ScanResult.swift
import Foundation

struct ScanResult: Identifiable, Equatable {
    let id: UUID
    let rawText: String
    let ingredients: [Ingredient]
    let matches: [MatchResult]
    let overallStatus: ScanStatus
    let scannedAt: Date
    
    enum ScanStatus: Equatable {
        case safe
        case warning(count: Int)
        case unsafe(count: Int)
    }
}
```

- [ ] **Step 13: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanResultTests`
Expected: PASS

- [ ] **Step 14: Commit domain models**

```bash
git add ScanBite/ScanBite/Models/Domain/ ScanBite/ScanBiteTests/Models/
git commit -m "feat: add domain models (Ingredient, WordGroup, MatchResult, ScanResult) with tests"
```

---

## Task 3: Built-In Word Groups Data

**Goal:** Create static allergen and dietary restriction word lists bundled with the app

**Files:**
- Create: `ScanBite/ScanBite/Resources/Data/BuiltInAllergens.json`
- Create: `ScanBite/ScanBite/Models/Data/BuiltInWordGroups.swift`
- Test: `ScanBite/ScanBiteTests/Models/BuiltInWordGroupsTests.swift`

- [ ] **Step 1: Create allergens JSON file**

```json
// ScanBite/ScanBite/Resources/Data/BuiltInAllergens.json
[
  {
    "name": "Gluten",
    "keywords": [
      "wheat", "barley", "rye", "spelt", "kamut", "triticale",
      "wheat flour", "wheat starch", "wheat protein", "vital wheat gluten",
      "barley malt", "malt extract", "malt syrup", "malt flavoring"
    ],
    "severity": "unsafe"
  },
  {
    "name": "Lactose/Dairy",
    "keywords": [
      "milk", "cream", "butter", "cheese", "yogurt", "lactose",
      "whey", "casein", "caseinate", "curds", "ghee",
      "milk powder", "milk solids", "milk protein", "dairy"
    ],
    "severity": "warning"
  },
  {
    "name": "Nuts",
    "keywords": [
      "peanuts", "peanut", "almonds", "almond", "cashews", "cashew",
      "walnuts", "walnut", "pecans", "pecan", "hazelnuts", "hazelnut",
      "pistachios", "pistachio", "macadamia", "brazil nuts",
      "peanut butter", "peanut oil", "nut oil", "tree nuts"
    ],
    "severity": "unsafe"
  },
  {
    "name": "Eggs",
    "keywords": [
      "egg", "eggs", "egg white", "egg yolk", "albumen",
      "egg powder", "egg protein", "mayonnaise", "meringue"
    ],
    "severity": "warning"
  },
  {
    "name": "Soy",
    "keywords": [
      "soy", "soya", "soybean", "soybeans", "soy protein",
      "soy lecithin", "tofu", "tempeh", "miso", "edamame",
      "soy sauce", "soy oil", "textured vegetable protein", "TVP"
    ],
    "severity": "warning"
  },
  {
    "name": "Fish",
    "keywords": [
      "fish", "anchovy", "anchovies", "tuna", "salmon", "cod",
      "fish sauce", "fish oil", "fish protein", "seafood"
    ],
    "severity": "unsafe"
  },
  {
    "name": "Shellfish",
    "keywords": [
      "shrimp", "prawn", "crab", "lobster", "crayfish", "shellfish",
      "oyster", "clam", "mussel", "scallop", "crustacean"
    ],
    "severity": "unsafe"
  },
  {
    "name": "Sesame",
    "keywords": [
      "sesame", "sesame seeds", "sesame oil", "tahini", "sesamol"
    ],
    "severity": "warning"
  },
  {
    "name": "Animal-Derived (Non-Vegan)",
    "keywords": [
      "gelatin", "gelatine", "honey", "beeswax", "carmine", "cochineal",
      "shellac", "casein", "whey", "albumin", "rennet", "lard",
      "tallow", "suet", "isinglass", "E120", "E441", "E542",
      "E901", "E904", "E910", "E920", "E966", "E1105"
    ],
    "severity": "warning"
  }
]
```

- [ ] **Step 2: Write failing test for loading built-in word groups**

```swift
// ScanBite/ScanBiteTests/Models/BuiltInWordGroupsTests.swift
import XCTest
@testable import ScanBite

final class BuiltInWordGroupsTests: XCTestCase {
    func testLoadBuiltInWordGroups() {
        let wordGroups = BuiltInWordGroups.all
        
        XCTAssertFalse(wordGroups.isEmpty)
        XCTAssertTrue(wordGroups.allSatisfy { $0.isBuiltIn })
    }
    
    func testGlutenWordGroup() {
        let gluten = BuiltInWordGroups.all.first { $0.name == "Gluten" }
        
        XCTAssertNotNil(gluten)
        XCTAssertEqual(gluten?.severity, .unsafe)
        XCTAssertTrue(gluten?.keywords.contains("wheat") ?? false)
        XCTAssertTrue(gluten?.keywords.contains("barley") ?? false)
    }
    
    func testLactoseWordGroup() {
        let lactose = BuiltInWordGroups.all.first { $0.name == "Lactose/Dairy" }
        
        XCTAssertNotNil(lactose)
        XCTAssertEqual(lactose?.severity, .warning)
        XCTAssertTrue(lactose?.keywords.contains("milk") ?? false)
    }
    
    func testNutsWordGroup() {
        let nuts = BuiltInWordGroups.all.first { $0.name == "Nuts" }
        
        XCTAssertNotNil(nuts)
        XCTAssertEqual(nuts?.severity, .unsafe)
        XCTAssertTrue(nuts?.keywords.contains("peanuts") ?? false)
    }
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/BuiltInWordGroupsTests`
Expected: FAIL

- [ ] **Step 4: Implement BuiltInWordGroups loader**

```swift
// ScanBite/ScanBite/Models/Data/BuiltInWordGroups.swift
import Foundation

struct BuiltInWordGroups {
    static let all: [WordGroup] = {
        guard let url = Bundle.main.url(forResource: "BuiltInAllergens", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONDecoder().decode([WordGroupJSON].self, from: data) else {
            return []
        }
        
        return json.map { item in
            WordGroup(
                id: UUID(),
                name: item.name,
                keywords: item.keywords,
                isBuiltIn: true,
                severity: WordGroup.Severity(rawValue: item.severity) ?? .warning,
                createdAt: Date()
            )
        }
    }()
    
    private struct WordGroupJSON: Codable {
        let name: String
        let keywords: [String]
        let severity: String
    }
}
```

- [ ] **Step 5: Add BuiltInAllergens.json to Xcode project target**

Note: Manually add the JSON file to the ScanBite target in Xcode by dragging it into the project navigator and ensuring "Copy items if needed" and "ScanBite" target are checked.

- [ ] **Step 6: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/BuiltInWordGroupsTests`
Expected: PASS

- [ ] **Step 7: Commit built-in word groups**

```bash
git add ScanBite/ScanBite/Resources/Data/ ScanBite/ScanBite/Models/Data/ ScanBite/ScanBiteTests/Models/BuiltInWordGroupsTests.swift
git commit -m "feat: add built-in allergen word groups with JSON data and loader"
```

---

## Task 4: Ingredient Parser - Core Business Logic

**Goal:** Parse raw OCR text into structured ingredients and match against word groups (TDD)

**Files:**
- Create: `ScanBite/ScanBite/Services/Parsing/IngredientParser.swift`
- Test: `ScanBite/ScanBiteTests/Services/Parsing/IngredientParserTests.swift`

- [ ] **Step 1: Write failing tests for ingredient parsing**

```swift
// ScanBite/ScanBiteTests/Services/Parsing/IngredientParserTests.swift
import XCTest
@testable import ScanBite

final class IngredientParserTests: XCTestCase {
    var parser: IngredientParser!
    
    override func setUp() {
        super.setUp()
        parser = IngredientParser()
    }
    
    func testParseSimpleIngredients() {
        let text = "water, salt, sugar"
        let ingredients = parser.parse(text: text)
        
        XCTAssertEqual(ingredients.count, 3)
        XCTAssertEqual(ingredients[0].name, "water")
        XCTAssertEqual(ingredients[0].normalizedName, "water")
        XCTAssertEqual(ingredients[0].position, 0)
        
        XCTAssertEqual(ingredients[1].name, "salt")
        XCTAssertEqual(ingredients[2].name, "sugar")
    }
    
    func testParseWithCapitalization() {
        let text = "Water, SALT, Sugar"
        let ingredients = parser.parse(text: text)
        
        XCTAssertEqual(ingredients.count, 3)
        XCTAssertEqual(ingredients[0].normalizedName, "water")
        XCTAssertEqual(ingredients[1].normalizedName, "salt")
        XCTAssertEqual(ingredients[2].normalizedName, "sugar")
    }
    
    func testParseWithParentheses() {
        let text = "wheat flour (enriched), salt"
        let ingredients = parser.parse(text: text)
        
        XCTAssertEqual(ingredients.count, 2)
        XCTAssertTrue(ingredients[0].name.contains("wheat flour"))
    }
    
    func testParseEmptyText() {
        let text = ""
        let ingredients = parser.parse(text: text)
        
        XCTAssertEqual(ingredients.count, 0)
    }
    
    func testMatchIngredientsAgainstWordGroups() {
        let ingredients = [
            Ingredient(id: UUID(), name: "wheat flour", normalizedName: "wheat flour", position: 0),
            Ingredient(id: UUID(), name: "water", normalizedName: "water", position: 1),
            Ingredient(id: UUID(), name: "salt", normalizedName: "salt", position: 2)
        ]
        
        let glutenGroup = WordGroup(
            id: UUID(),
            name: "Gluten",
            keywords: ["wheat", "barley", "rye"],
            isBuiltIn: true,
            severity: .unsafe,
            createdAt: Date()
        )
        
        let matches = parser.match(ingredients: ingredients, against: [glutenGroup])
        
        XCTAssertEqual(matches.count, 1)
        XCTAssertEqual(matches[0].ingredient.name, "wheat flour")
        XCTAssertEqual(matches[0].matchedKeyword, "wheat")
        XCTAssertEqual(matches[0].wordGroup.name, "Gluten")
    }
    
    func testMatchMultipleKeywordsInSameIngredient() {
        let ingredients = [
            Ingredient(id: UUID(), name: "milk chocolate", normalizedName: "milk chocolate", position: 0)
        ]
        
        let lactoseGroup = WordGroup(
            id: UUID(),
            name: "Lactose",
            keywords: ["milk", "cream"],
            isBuiltIn: true,
            severity: .warning,
            createdAt: Date()
        )
        
        let matches = parser.match(ingredients: ingredients, against: [lactoseGroup])
        
        XCTAssertEqual(matches.count, 1)
        XCTAssertEqual(matches[0].matchedKeyword, "milk")
    }
    
    func testNoMatchesWhenNoKeywordsFound() {
        let ingredients = [
            Ingredient(id: UUID(), name: "water", normalizedName: "water", position: 0),
            Ingredient(id: UUID(), name: "salt", normalizedName: "salt", position: 1)
        ]
        
        let glutenGroup = WordGroup(
            id: UUID(),
            name: "Gluten",
            keywords: ["wheat"],
            isBuiltIn: true,
            severity: .unsafe,
            createdAt: Date()
        )
        
        let matches = parser.match(ingredients: ingredients, against: [glutenGroup])
        
        XCTAssertEqual(matches.count, 0)
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/IngredientParserTests`
Expected: FAIL with "Use of unresolved identifier 'IngredientParser'"

- [ ] **Step 3: Implement IngredientParser with parse method**

```swift
// ScanBite/ScanBite/Services/Parsing/IngredientParser.swift
import Foundation

protocol IngredientParserProtocol {
    func parse(text: String) -> [Ingredient]
    func match(ingredients: [Ingredient], against wordGroups: [WordGroup]) -> [MatchResult]
}

final class IngredientParser: IngredientParserProtocol {
    func parse(text: String) -> [Ingredient] {
        guard !text.isEmpty else { return [] }
        
        // Split by commas and semicolons
        let components = text.components(separatedBy: CharacterSet(charactersIn: ",;"))
        
        return components
            .enumerated()
            .map { index, component in
                let trimmed = component.trimmingCharacters(in: .whitespacesAndNewlines)
                return Ingredient(
                    id: UUID(),
                    name: trimmed,
                    normalizedName: trimmed.lowercased(),
                    position: index
                )
            }
            .filter { !$0.name.isEmpty }
    }
    
    func match(ingredients: [Ingredient], against wordGroups: [WordGroup]) -> [MatchResult] {
        var matches: [MatchResult] = []
        
        for ingredient in ingredients {
            for wordGroup in wordGroups {
                for keyword in wordGroup.keywords {
                    if ingredient.normalizedName.contains(keyword.lowercased()) {
                        let match = MatchResult(
                            id: UUID(),
                            ingredient: ingredient,
                            matchedKeyword: keyword,
                            wordGroup: wordGroup
                        )
                        matches.append(match)
                        break // Only match once per word group per ingredient
                    }
                }
            }
        }
        
        return matches
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/IngredientParserTests`
Expected: PASS

- [ ] **Step 5: Commit ingredient parser**

```bash
git add ScanBite/ScanBite/Services/Parsing/ ScanBite/ScanBiteTests/Services/Parsing/
git commit -m "feat: add ingredient parser with matching logic (TDD)"
```

---

## Task 5: Scan Result Builder

**Goal:** Aggregate match results and determine overall scan status (safe/warning/unsafe)

**Files:**
- Create: `ScanBite/ScanBite/Services/Parsing/ScanResultBuilder.swift`
- Test: `ScanBite/ScanBiteTests/Services/Parsing/ScanResultBuilderTests.swift`

- [ ] **Step 1: Write failing tests for scan result builder**

```swift
// ScanBite/ScanBiteTests/Services/Parsing/ScanResultBuilderTests.swift
import XCTest
@testable import ScanBite

final class ScanResultBuilderTests: XCTestCase {
    var builder: ScanResultBuilder!
    
    override func setUp() {
        super.setUp()
        builder = ScanResultBuilder()
    }
    
    func testBuildSafeResult() {
        let ingredients = [
            Ingredient(id: UUID(), name: "water", normalizedName: "water", position: 0),
            Ingredient(id: UUID(), name: "salt", normalizedName: "salt", position: 1)
        ]
        
        let result = builder.build(
            rawText: "water, salt",
            ingredients: ingredients,
            matches: []
        )
        
        XCTAssertEqual(result.overallStatus, .safe)
        XCTAssertEqual(result.ingredients.count, 2)
        XCTAssertEqual(result.matches.count, 0)
    }
    
    func testBuildWarningResult() {
        let ingredient = Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 0)
        let wordGroup = WordGroup(
            id: UUID(),
            name: "Lactose",
            keywords: ["milk"],
            isBuiltIn: true,
            severity: .warning,
            createdAt: Date()
        )
        let match = MatchResult(id: UUID(), ingredient: ingredient, matchedKeyword: "milk", wordGroup: wordGroup)
        
        let result = builder.build(
            rawText: "milk, water",
            ingredients: [ingredient],
            matches: [match]
        )
        
        if case .warning(let count) = result.overallStatus {
            XCTAssertEqual(count, 1)
        } else {
            XCTFail("Expected warning status")
        }
    }
    
    func testBuildUnsafeResultTakesPrecedence() {
        let ingredient1 = Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 0)
        let ingredient2 = Ingredient(id: UUID(), name: "peanuts", normalizedName: "peanuts", position: 1)
        
        let warningGroup = WordGroup(
            id: UUID(),
            name: "Lactose",
            keywords: ["milk"],
            isBuiltIn: true,
            severity: .warning,
            createdAt: Date()
        )
        let unsafeGroup = WordGroup(
            id: UUID(),
            name: "Nuts",
            keywords: ["peanuts"],
            isBuiltIn: true,
            severity: .unsafe,
            createdAt: Date()
        )
        
        let match1 = MatchResult(id: UUID(), ingredient: ingredient1, matchedKeyword: "milk", wordGroup: warningGroup)
        let match2 = MatchResult(id: UUID(), ingredient: ingredient2, matchedKeyword: "peanuts", wordGroup: unsafeGroup)
        
        let result = builder.build(
            rawText: "milk, peanuts",
            ingredients: [ingredient1, ingredient2],
            matches: [match1, match2]
        )
        
        // Unsafe takes precedence over warning
        if case .unsafe(let count) = result.overallStatus {
            XCTAssertEqual(count, 1)
        } else {
            XCTFail("Expected unsafe status")
        }
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanResultBuilderTests`
Expected: FAIL

- [ ] **Step 3: Implement ScanResultBuilder**

```swift
// ScanBite/ScanBite/Services/Parsing/ScanResultBuilder.swift
import Foundation

final class ScanResultBuilder {
    func build(rawText: String, ingredients: [Ingredient], matches: [MatchResult]) -> ScanResult {
        let status = determineStatus(from: matches)
        
        return ScanResult(
            id: UUID(),
            rawText: rawText,
            ingredients: ingredients,
            matches: matches,
            overallStatus: status,
            scannedAt: Date()
        )
    }
    
    private func determineStatus(from matches: [MatchResult]) -> ScanResult.ScanStatus {
        guard !matches.isEmpty else {
            return .safe
        }
        
        let unsafeMatches = matches.filter { $0.severity == .unsafe }
        if !unsafeMatches.isEmpty {
            return .unsafe(count: unsafeMatches.count)
        }
        
        let warningMatches = matches.filter { $0.severity == .warning }
        if !warningMatches.isEmpty {
            return .warning(count: warningMatches.count)
        }
        
        return .safe
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanResultBuilderTests`
Expected: PASS

- [ ] **Step 5: Commit scan result builder**

```bash
git add ScanBite/ScanBite/Services/Parsing/ScanResultBuilder.swift ScanBite/ScanBiteTests/Services/Parsing/ScanResultBuilderTests.swift
git commit -m "feat: add scan result builder with status determination logic (TDD)"
```

---

## Task 6: OCR Service with Vision Framework

**Goal:** Extract text from images using Apple's Vision framework

**Files:**
- Create: `ScanBite/ScanBite/Services/OCR/OCRService.swift`
- Create: `ScanBite/ScanBite/Services/OCR/OCRError.swift`
- Test: `ScanBite/ScanBiteTests/Services/OCR/OCRServiceTests.swift`

- [ ] **Step 1: Create OCRError enum**

```swift
// ScanBite/ScanBite/Services/OCR/OCRError.swift
import Foundation

enum OCRError: Error, LocalizedError {
    case invalidImage
    case noTextFound
    case recognitionFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "The provided image is invalid"
        case .noTextFound:
            return "No text was detected in the image"
        case .recognitionFailed(let error):
            return "Text recognition failed: \(error.localizedDescription)"
        }
    }
}
```

- [ ] **Step 2: Write failing test for OCR service**

```swift
// ScanBite/ScanBiteTests/Services/OCR/OCRServiceTests.swift
import XCTest
@testable import ScanBite

final class OCRServiceTests: XCTestCase {
    var ocrService: VisionOCRService!
    
    override func setUp() {
        super.setUp()
        ocrService = VisionOCRService()
    }
    
    func testRecognizeTextFromValidImage() async throws {
        // Create a simple test image with text
        let image = createTestImage(with: "Test Ingredient List")
        
        let text = try await ocrService.recognizeText(from: image)
        
        XCTAssertFalse(text.isEmpty)
    }
    
    // Helper to create a UIImage with text for testing
    private func createTestImage(with text: String) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 300, height: 100))
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: CGSize(width: 300, height: 100)))
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 20),
                .foregroundColor: UIColor.black
            ]
            
            let attributedString = NSAttributedString(string: text, attributes: attributes)
            attributedString.draw(at: CGPoint(x: 10, y: 40))
        }
    }
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/OCRServiceTests`
Expected: FAIL

- [ ] **Step 4: Implement VisionOCRService**

```swift
// ScanBite/ScanBite/Services/OCR/OCRService.swift
import UIKit
import Vision

protocol OCRServiceProtocol {
    func recognizeText(from image: UIImage) async throws -> String
}

final class VisionOCRService: OCRServiceProtocol {
    func recognizeText(from image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: OCRError.recognitionFailed(error))
                    return
                }
                
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(throwing: OCRError.noTextFound)
                    return
                }
                
                let recognizedStrings = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }
                
                if recognizedStrings.isEmpty {
                    continuation.resume(throwing: OCRError.noTextFound)
                } else {
                    let fullText = recognizedStrings.joined(separator: " ")
                    continuation.resume(returning: fullText)
                }
            }
            
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["en-US"]
            request.usesLanguageCorrection = true
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(throwing: OCRError.recognitionFailed(error))
                }
            }
        }
    }
}
```

- [ ] **Step 5: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/OCRServiceTests`
Expected: PASS

- [ ] **Step 6: Commit OCR service**

```bash
git add ScanBite/ScanBite/Services/OCR/ ScanBite/ScanBiteTests/Services/OCR/
git commit -m "feat: add Vision OCR service with async/await (TDD)"
```

---

## Task 7: Camera Service with AVFoundation

**Goal:** Handle camera permissions, session management, and photo capture

**Files:**
- Create: `ScanBite/ScanBite/Services/Camera/CameraService.swift`
- Create: `ScanBite/ScanBite/Services/Camera/CameraError.swift`

- [ ] **Step 1: Create CameraError enum**

```swift
// ScanBite/ScanBite/Services/Camera/CameraError.swift
import Foundation

enum CameraError: Error, LocalizedError {
    case unauthorized
    case sessionSetupFailed
    case captureFailed
    
    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Camera access is not authorized"
        case .sessionSetupFailed:
            return "Failed to setup camera session"
        case .captureFailed:
            return "Failed to capture photo"
        }
    }
}
```

- [ ] **Step 2: Implement CameraService with @Observable**

```swift
// ScanBite/ScanBite/Services/Camera/CameraService.swift
import AVFoundation
import UIKit
import Observation

@Observable
final class CameraService: NSObject {
    var isAuthorized: Bool = false
    private(set) var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var photoContinuation: CheckedContinuation<UIImage, Error>?
    
    override init() {
        super.init()
    }
    
    func requestPermission() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            isAuthorized = true
            return true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            isAuthorized = granted
            return granted
        default:
            isAuthorized = false
            return false
        }
    }
    
    func startSession() throws {
        guard isAuthorized else {
            throw CameraError.unauthorized
        }
        
        let session = AVCaptureSession()
        session.sessionPreset = .photo
        
        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              session.canAddInput(videoInput) else {
            throw CameraError.sessionSetupFailed
        }
        
        session.addInput(videoInput)
        
        let photoOutput = AVCapturePhotoOutput()
        guard session.canAddOutput(photoOutput) else {
            throw CameraError.sessionSetupFailed
        }
        
        session.addOutput(photoOutput)
        self.photoOutput = photoOutput
        
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
        
        self.captureSession = session
    }
    
    func stopSession() {
        captureSession?.stopRunning()
        captureSession = nil
    }
    
    func capturePhoto() async throws -> UIImage {
        guard let photoOutput = photoOutput else {
            throw CameraError.captureFailed
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            self.photoContinuation = continuation
            
            let settings = AVCapturePhotoSettings()
            photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            photoContinuation?.resume(throwing: error)
            photoContinuation = nil
            return
        }
        
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            photoContinuation?.resume(throwing: CameraError.captureFailed)
            photoContinuation = nil
            return
        }
        
        photoContinuation?.resume(returning: image)
        photoContinuation = nil
    }
}
```

- [ ] **Step 3: Verify CameraService compiles**

Run: `xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build`
Expected: Build succeeds

- [ ] **Step 4: Commit camera service**

```bash
git add ScanBite/ScanBite/Services/Camera/
git commit -m "feat: add camera service with AVFoundation and @Observable"
```

---

## Task 8: Scanner ViewModel - Orchestration Layer

**Goal:** Coordinate camera, OCR, parsing, and result building into cohesive scanning flow

**Files:**
- Create: `ScanBite/ScanBite/Features/Scanner/ViewModels/ScannerViewModel.swift`
- Test: `ScanBite/ScanBiteTests/ViewModels/ScannerViewModelTests.swift`

- [ ] **Step 1: Write failing test for ScannerViewModel**

```swift
// ScanBite/ScanBiteTests/ViewModels/ScannerViewModelTests.swift
import XCTest
@testable import ScanBite

final class ScannerViewModelTests: XCTestCase {
    var viewModel: ScannerViewModel!
    var mockOCRService: MockOCRService!
    var mockCameraService: MockCameraService!
    
    override func setUp() {
        super.setUp()
        mockOCRService = MockOCRService()
        mockCameraService = MockCameraService()
        let parser = IngredientParser()
        let builder = ScanResultBuilder()
        
        viewModel = ScannerViewModel(
            cameraService: mockCameraService,
            ocrService: mockOCRService,
            parser: parser,
            resultBuilder: builder,
            activeWordGroups: BuiltInWordGroups.all
        )
    }
    
    func testInitialState() {
        XCTAssertEqual(viewModel.scanState, .idle)
        XCTAssertNil(viewModel.currentResult)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testStartCameraSuccess() async {
        mockCameraService.shouldAuthorize = true
        
        await viewModel.startCamera()
        
        XCTAssertTrue(mockCameraService.didRequestPermission)
        XCTAssertTrue(mockCameraService.didStartSession)
    }
    
    func testCaptureAndScanSuccess() async {
        mockCameraService.shouldAuthorize = true
        mockOCRService.textToReturn = "water, wheat flour, salt"
        
        await viewModel.startCamera()
        await viewModel.captureAndScan()
        
        if case .completed(let result) = viewModel.scanState {
            XCTAssertNotNil(result)
            XCTAssertGreaterThan(result.ingredients.count, 0)
        } else {
            XCTFail("Expected completed state")
        }
    }
}

// Mock services
final class MockOCRService: OCRServiceProtocol {
    var textToReturn: String = ""
    var shouldThrowError: Bool = false
    
    func recognizeText(from image: UIImage) async throws -> String {
        if shouldThrowError {
            throw OCRError.noTextFound
        }
        return textToReturn
    }
}

final class MockCameraService {
    var shouldAuthorize: Bool = false
    var didRequestPermission: Bool = false
    var didStartSession: Bool = false
    
    func requestPermission() async -> Bool {
        didRequestPermission = true
        return shouldAuthorize
    }
    
    func startSession() throws {
        didStartSession = true
    }
    
    func capturePhoto() async throws -> UIImage {
        return UIImage()
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScannerViewModelTests`
Expected: FAIL

- [ ] **Step 3: Implement ScannerViewModel**

```swift
// ScanBite/ScanBite/Features/Scanner/ViewModels/ScannerViewModel.swift
import Foundation
import UIKit
import Observation

@Observable
final class ScannerViewModel {
    var scanState: ScanState = .idle
    var currentResult: ScanResult?
    var errorMessage: String?
    
    private let cameraService: CameraService
    private let ocrService: OCRServiceProtocol
    private let parser: IngredientParserProtocol
    private let resultBuilder: ScanResultBuilder
    private let activeWordGroups: [WordGroup]
    
    enum ScanState: Equatable {
        case idle
        case scanning
        case processing
        case completed(ScanResult)
        case error(String)
        
        static func == (lhs: ScanState, rhs: ScanState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle),
                 (.scanning, .scanning),
                 (.processing, .processing):
                return true
            case (.completed, .completed),
                 (.error, .error):
                return true
            default:
                return false
            }
        }
    }
    
    init(
        cameraService: CameraService,
        ocrService: OCRServiceProtocol,
        parser: IngredientParserProtocol,
        resultBuilder: ScanResultBuilder,
        activeWordGroups: [WordGroup]
    ) {
        self.cameraService = cameraService
        self.ocrService = ocrService
        self.parser = parser
        self.resultBuilder = resultBuilder
        self.activeWordGroups = activeWordGroups
    }
    
    @MainActor
    func startCamera() async {
        do {
            let authorized = await cameraService.requestPermission()
            guard authorized else {
                scanState = .error("Camera access denied")
                errorMessage = "Please enable camera access in Settings"
                return
            }
            
            try cameraService.startSession()
            scanState = .idle
        } catch {
            scanState = .error(error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }
    
    @MainActor
    func captureAndScan() async {
        scanState = .scanning
        
        do {
            let image = try await cameraService.capturePhoto()
            scanState = .processing
            
            let rawText = try await ocrService.recognizeText(from: image)
            let ingredients = parser.parse(text: rawText)
            let matches = parser.match(ingredients: ingredients, against: activeWordGroups)
            let result = resultBuilder.build(rawText: rawText, ingredients: ingredients, matches: matches)
            
            currentResult = result
            scanState = .completed(result)
        } catch {
            scanState = .error(error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }
    
    @MainActor
    func reset() {
        scanState = .idle
        currentResult = nil
        errorMessage = nil
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScannerViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit scanner view model**

```bash
git add ScanBite/ScanBite/Features/Scanner/ViewModels/ ScanBite/ScanBiteTests/ViewModels/
git commit -m "feat: add scanner view model with orchestration logic (TDD)"
```

---

## Task 9: Reusable UI Components

**Goal:** Create foundational UI components referenced by feature views

**Files:**
- Create: `ScanBite/ScanBite/Components/Buttons/PrimaryButton.swift`
- Create: `ScanBite/ScanBite/Components/Buttons/ScanButton.swift`
- Create: `ScanBite/ScanBite/Components/Cards/StatusCard.swift`

- [ ] **Step 1: Create PrimaryButton component**

```swift
// ScanBite/ScanBite/Components/Buttons/PrimaryButton.swift
import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppFonts.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(AppColors.primary)
                .cornerRadius(AppCornerRadius.medium)
        }
        .buttonStyle(BouncyButtonStyle())
    }
}

struct BouncyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(AppAnimations.bouncy, value: configuration.isPressed)
    }
}

#Preview {
    PrimaryButton(title: "Scan Product") {
        print("Tapped")
    }
    .padding()
}
```

- [ ] **Step 2: Create ScanButton component**

```swift
// ScanBite/ScanBite/Components/Buttons/ScanButton.swift
import SwiftUI

struct ScanButton: View {
    let isScanning: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(AppColors.primary)
                    .frame(width: 70, height: 70)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                
                if isScanning {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                } else {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white)
                }
            }
        }
        .disabled(isScanning)
        .buttonStyle(BouncyButtonStyle())
    }
}

#Preview {
    VStack(spacing: 20) {
        ScanButton(isScanning: false) {
            print("Scan")
        }
        
        ScanButton(isScanning: true) {
            print("Scanning...")
        }
    }
}
```

- [ ] **Step 3: Create StatusCard component**

```swift
// ScanBite/ScanBite/Components/Cards/StatusCard.swift
import SwiftUI

struct StatusCard: View {
    let status: ScanResult.ScanStatus
    let matchCount: Int
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundColor(statusColor)
            
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(statusTitle)
                    .font(AppFonts.title2)
                    .foregroundColor(AppColors.primaryText)
                
                Text(statusMessage)
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
        }
        .padding(AppSpacing.lg)
        .background(AppColors.secondaryBackground)
        .cornerRadius(AppCornerRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AppCornerRadius.large)
                .stroke(statusColor, lineWidth: 2)
        )
    }
    
    private var iconName: String {
        switch status {
        case .safe:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .unsafe:
            return "xmark.circle.fill"
        }
    }
    
    private var statusColor: Color {
        switch status {
        case .safe:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .unsafe:
            return AppColors.danger
        }
    }
    
    private var statusTitle: String {
        switch status {
        case .safe:
            return "Safe"
        case .warning:
            return "Warning"
        case .unsafe:
            return "Not Recommended"
        }
    }
    
    private var statusMessage: String {
        switch status {
        case .safe:
            return "No allergens detected"
        case .warning(let count):
            return "\(count) potential concern\(count == 1 ? "" : "s") found"
        case .unsafe(let count):
            return "\(count) allergen\(count == 1 ? "" : "s") detected"
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        StatusCard(status: .safe, matchCount: 0)
        StatusCard(status: .warning(count: 2), matchCount: 2)
        StatusCard(status: .unsafe(count: 1), matchCount: 1)
    }
    .padding()
}
```

- [ ] **Step 4: Verify components compile**

Run: `xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build`
Expected: Build succeeds

- [ ] **Step 5: Commit UI components**

```bash
git add ScanBite/ScanBite/Components/
git commit -m "feat: add reusable UI components (buttons, cards)"
```

---

## Task 10: Scanner View - Main Scanning Interface

**Goal:** Create camera preview with scan button that triggers OCR pipeline

**Files:**
- Create: `ScanBite/ScanBite/Features/Scanner/Views/ScannerView.swift`
- Create: `ScanBite/ScanBite/Services/Camera/CameraPreviewLayer.swift`
- Modify: `ScanBite/ScanBite/ScanBiteApp.swift`

- [ ] **Step 1: Create CameraPreviewLayer wrapper**

```swift
// ScanBite/ScanBite/Services/Camera/CameraPreviewLayer.swift
import SwiftUI
import AVFoundation

struct CameraPreviewLayer: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        context.coordinator.previewLayer = previewLayer
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            context.coordinator.previewLayer?.frame = uiView.bounds
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var previewLayer: AVCaptureVideoPreviewLayer?
    }
}
```

- [ ] **Step 2: Create ScannerView**

```swift
// ScanBite/ScanBite/Features/Scanner/Views/ScannerView.swift
import SwiftUI

struct ScannerView: View {
    @State private var viewModel: ScannerViewModel
    @State private var navigateToResult: Bool = false
    
    init(viewModel: ScannerViewModel) {
        self._viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Camera preview
                if let session = viewModel.cameraService.captureSession {
                    CameraPreviewLayer(session: session)
                        .ignoresSafeArea()
                } else {
                    Color.black
                        .ignoresSafeArea()
                }
                
                // Overlay UI
                VStack {
                    Spacer()
                    
                    // Scan button
                    ScanButton(
                        isScanning: viewModel.scanState == .scanning || viewModel.scanState == .processing
                    ) {
                        Task {
                            await viewModel.captureAndScan()
                        }
                    }
                    .padding(.bottom, AppSpacing.xxl)
                    
                    // Error message
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(AppFonts.caption)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.red.opacity(0.8))
                            .cornerRadius(AppCornerRadius.small)
                            .padding()
                    }
                }
            }
            .navigationTitle("Scan Product")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.startCamera()
            }
            .onChange(of: viewModel.scanState) { oldValue, newValue in
                if case .completed = newValue {
                    navigateToResult = true
                }
            }
            .navigationDestination(isPresented: $navigateToResult) {
                if let result = viewModel.currentResult {
                    ResultView(result: result) {
                        viewModel.reset()
                        navigateToResult = false
                    }
                }
            }
        }
    }
}

#Preview {
    let cameraService = CameraService()
    let ocrService = VisionOCRService()
    let parser = IngredientParser()
    let builder = ScanResultBuilder()
    
    let viewModel = ScannerViewModel(
        cameraService: cameraService,
        ocrService: ocrService,
        parser: parser,
        resultBuilder: builder,
        activeWordGroups: BuiltInWordGroups.all
    )
    
    return ScannerView(viewModel: viewModel)
}
```

- [ ] **Step 3: Update ScanBiteApp to use ScannerView**

```swift
// ScanBite/ScanBite/ScanBiteApp.swift
import SwiftUI

@main
struct ScanBiteApp: App {
    var body: some Scene {
        WindowGroup {
            ScannerView(
                viewModel: ScannerViewModel(
                    cameraService: CameraService(),
                    ocrService: VisionOCRService(),
                    parser: IngredientParser(),
                    resultBuilder: ScanResultBuilder(),
                    activeWordGroups: BuiltInWordGroups.all
                )
            )
        }
    }
}
```

- [ ] **Step 4: Add camera permission to Info.plist**

Note: Manually add `NSCameraUsageDescription` key to Info.plist in Xcode with value: "ScanBite needs camera access to scan ingredient labels"

- [ ] **Step 5: Build and verify in simulator**

Run: `xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build`
Expected: Build succeeds

- [ ] **Step 6: Commit scanner view**

```bash
git add ScanBite/ScanBite/Features/Scanner/Views/ ScanBite/ScanBite/Services/Camera/CameraPreviewLayer.swift ScanBite/ScanBite/ScanBiteApp.swift
git commit -m "feat: add scanner view with camera preview and scan button"
```

---

## Task 11: Result View - Display Scan Results

**Goal:** Show scan results with status, highlighted matches, and ingredient list

**Files:**
- Create: `ScanBite/ScanBite/Features/Results/Views/ResultView.swift`
- Create: `ScanBite/ScanBite/Features/Results/Views/MatchResultCard.swift`

- [ ] **Step 1: Create MatchResultCard component**

```swift
// ScanBite/ScanBite/Features/Results/Views/MatchResultCard.swift
import SwiftUI

struct MatchResultCard: View {
    let match: MatchResult
    
    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.md) {
            // Severity indicator
            Circle()
                .fill(severityColor)
                .frame(width: 12, height: 12)
                .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(match.ingredient.name)
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.primaryText)
                
                HStack {
                    Text("Contains:")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(match.matchedKeyword)
                        .font(AppFonts.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(severityColor)
                }
                
                Text(match.wordGroup.name)
                    .font(AppFonts.caption2)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, 4)
                    .background(severityColor.opacity(0.2))
                    .cornerRadius(AppCornerRadius.small)
            }
            
            Spacer()
        }
        .padding(AppSpacing.md)
        .background(AppColors.secondaryBackground)
        .cornerRadius(AppCornerRadius.medium)
    }
    
    private var severityColor: Color {
        switch match.severity {
        case .safe:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .unsafe:
            return AppColors.danger
        }
    }
}
```

- [ ] **Step 2: Create ResultView**

```swift
// ScanBite/ScanBite/Features/Results/Views/ResultView.swift
import SwiftUI

struct ResultView: View {
    let result: ScanResult
    let onRescan: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                // Status header
                StatusCard(
                    status: result.overallStatus,
                    matchCount: result.matches.count
                )
                .padding(.horizontal)
                
                // Matches section
                if !result.matches.isEmpty {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Detected Concerns")
                            .font(AppFonts.title2)
                            .foregroundColor(AppColors.primaryText)
                            .padding(.horizontal)
                        
                        ForEach(groupedMatches, id: \.severity) { group in
                            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                                Text(group.title)
                                    .font(AppFonts.headline)
                                    .foregroundColor(AppColors.secondaryText)
                                    .padding(.horizontal)
                                
                                ForEach(group.matches) { match in
                                    MatchResultCard(match: match)
                                        .padding(.horizontal)
                                }
                            }
                        }
                    }
                }
                
                // All ingredients section
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("All Ingredients (\(result.ingredients.count))")
                        .font(AppFonts.title2)
                        .foregroundColor(AppColors.primaryText)
                        .padding(.horizontal)
                    
                    Text(result.rawText)
                        .font(AppFonts.body)
                        .foregroundColor(AppColors.secondaryText)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.tertiaryBackground)
                        .cornerRadius(AppCornerRadius.medium)
                        .padding(.horizontal)
                }
                
                // Rescan button
                PrimaryButton(title: "Scan Another Product") {
                    onRescan()
                }
                .padding()
            }
            .padding(.vertical)
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var groupedMatches: [(severity: WordGroup.Severity, title: String, matches: [MatchResult])] {
        let unsafeMatches = result.matches.filter { $0.severity == .unsafe }
        let warningMatches = result.matches.filter { $0.severity == .warning }
        
        var groups: [(WordGroup.Severity, String, [MatchResult])] = []
        
        if !unsafeMatches.isEmpty {
            groups.append((.unsafe, "Allergens", unsafeMatches))
        }
        if !warningMatches.isEmpty {
            groups.append((.warning, "Warnings", warningMatches))
        }
        
        return groups
    }
}

#Preview {
    NavigationStack {
        ResultView(
            result: ScanResult(
                id: UUID(),
                rawText: "water, wheat flour, milk, salt",
                ingredients: [
                    Ingredient(id: UUID(), name: "water", normalizedName: "water", position: 0),
                    Ingredient(id: UUID(), name: "wheat flour", normalizedName: "wheat flour", position: 1),
                    Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 2),
                    Ingredient(id: UUID(), name: "salt", normalizedName: "salt", position: 3)
                ],
                matches: [
                    MatchResult(
                        id: UUID(),
                        ingredient: Ingredient(id: UUID(), name: "wheat flour", normalizedName: "wheat flour", position: 1),
                        matchedKeyword: "wheat",
                        wordGroup: WordGroup(id: UUID(), name: "Gluten", keywords: ["wheat"], isBuiltIn: true, severity: .unsafe, createdAt: Date())
                    ),
                    MatchResult(
                        id: UUID(),
                        ingredient: Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 2),
                        matchedKeyword: "milk",
                        wordGroup: WordGroup(id: UUID(), name: "Lactose", keywords: ["milk"], isBuiltIn: true, severity: .warning, createdAt: Date())
                    )
                ],
                overallStatus: .unsafe(count: 1),
                scannedAt: Date()
            ),
            onRescan: {}
        )
    }
}
```

- [ ] **Step 3: Verify ResultView compiles**

Run: `xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build`
Expected: Build succeeds

- [ ] **Step 4: Commit result view**

```bash
git add ScanBite/ScanBite/Features/Results/
git commit -m "feat: add result view with status display and match cards"
```

---

## Task 12: Integration Testing - Full Pipeline

**Goal:** Test end-to-end flow from OCR to result display

**Files:**
- Test: `ScanBite/ScanBiteTests/Integration/ScanPipelineIntegrationTests.swift`

- [ ] **Step 1: Write integration test for full scan pipeline**

```swift
// ScanBite/ScanBiteTests/Integration/ScanPipelineIntegrationTests.swift
import XCTest
@testable import ScanBite

final class ScanPipelineIntegrationTests: XCTestCase {
    var ocrService: VisionOCRService!
    var parser: IngredientParser!
    var builder: ScanResultBuilder!
    var wordGroups: [WordGroup]!
    
    override func setUp() {
        super.setUp()
        ocrService = VisionOCRService()
        parser = IngredientParser()
        builder = ScanResultBuilder()
        wordGroups = BuiltInWordGroups.all
    }
    
    func testFullPipelineWithGlutenIngredient() async throws {
        // Create test image with ingredient text
        let image = createTestImage(with: "Ingredients: Wheat Flour, Water, Salt")
        
        // OCR
        let rawText = try await ocrService.recognizeText(from: image)
        XCTAssertFalse(rawText.isEmpty)
        
        // Parse
        let ingredients = parser.parse(text: rawText)
        XCTAssertGreaterThan(ingredients.count, 0)
        
        // Match
        let matches = parser.match(ingredients: ingredients, against: wordGroups)
        
        // Build result
        let result = builder.build(rawText: rawText, ingredients: ingredients, matches: matches)
        
        // Verify gluten was detected
        let hasGlutenMatch = matches.contains { $0.wordGroup.name == "Gluten" }
        XCTAssertTrue(hasGlutenMatch, "Should detect gluten in wheat flour")
        
        // Verify unsafe status
        if case .unsafe = result.overallStatus {
            // Expected
        } else {
            XCTFail("Expected unsafe status for gluten")
        }
    }
    
    func testFullPipelineWithSafeIngredients() async throws {
        let image = createTestImage(with: "Ingredients: Water, Salt, Sugar")
        
        let rawText = try await ocrService.recognizeText(from: image)
        let ingredients = parser.parse(text: rawText)
        let matches = parser.match(ingredients: ingredients, against: wordGroups)
        let result = builder.build(rawText: rawText, ingredients: ingredients, matches: matches)
        
        XCTAssertEqual(matches.count, 0, "Safe ingredients should have no matches")
        XCTAssertEqual(result.overallStatus, .safe)
    }
    
    private func createTestImage(with text: String) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 400, height: 200))
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: CGSize(width: 400, height: 200)))
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 18),
                .foregroundColor: UIColor.black
            ]
            
            let attributedString = NSAttributedString(string: text, attributes: attributes)
            attributedString.draw(at: CGPoint(x: 20, y: 80))
        }
    }
}
```

- [ ] **Step 2: Run integration tests**

Run: `xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:ScanBiteTests/ScanPipelineIntegrationTests`
Expected: PASS

- [ ] **Step 3: Commit integration tests**

```bash
git add ScanBite/ScanBiteTests/Integration/
git commit -m "test: add integration tests for full scan pipeline"
```

---

## Verification

**How to test the complete implementation:**

1. **Build the app:**
   ```bash
   xcodebuild -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16' build
   ```
   Expected: Build succeeds with no errors

2. **Run all unit tests:**
   ```bash
   xcodebuild test -project ScanBite/ScanBite.xcodeproj -scheme ScanBite -destination 'platform=iOS Simulator,name=iPhone 16'
   ```
   Expected: All tests pass (80%+ coverage)

3. **Run the app in simulator:**
   - Open app → Camera permission prompt appears
   - Grant permission → Camera preview shows
   - Point at text (use product label photo or printed text)
   - Tap scan button → Processing indicator
   - View results → Status card + matched ingredients displayed
   - Tap "Scan Another Product" → Return to scanner

4. **Test with sample ingredient labels:**
   - Safe: "Water, Salt, Sugar" → Green "Safe" status
   - Warning: "Water, Milk, Salt" → Orange "Warning" with lactose match
   - Unsafe: "Wheat Flour, Water, Peanuts" → Red "Not Recommended" with gluten and nut matches

5. **Verify OCR accuracy:**
   - Test with various fonts and sizes
   - Test with different lighting conditions
   - Verify multi-language support (if applicable)

---

## Future Extensions (Not Implemented in This Plan)

The architecture supports these enhancements without major refactoring:

1. **Custom Word Groups** - SwiftData persistence for user-created lists
2. **Scan History** - Store past scans with SwiftData
3. **Barcode Scanning** - Add Vision barcode detection to camera service
4. **Multi-Language** - Extend OCR recognitionLanguages array
5. **Backend Sync** - Replace BuiltInWordGroups with API calls
6. **Nutritional Data** - Extend ScanResult model with macro/calorie info
7. **Export/Share** - Add sharing capability to ResultView
8. **Dark Mode Refinement** - Test and polish dark mode colors
9. **Accessibility** - Add VoiceOver labels and Dynamic Type support
10. **Performance Profiling** - Use Instruments to optimize OCR pipeline

---

## Critical Files Summary

**Must implement in order:**
1. Design System (Task 1)
2. Domain Models (Task 2)
3. Built-In Word Groups (Task 3)
4. Ingredient Parser (Task 4)
5. Scan Result Builder (Task 5)
6. OCR Service (Task 6)
7. Camera Service (Task 7)
8. Scanner ViewModel (Task 8)
9. UI Components (Task 9)
10. Scanner View (Task 10)
11. Result View (Task 11)
12. Integration Tests (Task 12)

**Total Files Created:** ~40 files
**Total Test Files:** ~10 test files
**Estimated Implementation Time:** 4-5 weeks (1 developer)
**Test Coverage Target:** 80%+
