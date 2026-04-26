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
