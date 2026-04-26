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
