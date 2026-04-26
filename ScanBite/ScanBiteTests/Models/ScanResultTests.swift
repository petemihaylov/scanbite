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
