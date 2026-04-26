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
