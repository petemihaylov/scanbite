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
