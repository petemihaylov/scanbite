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

    func testMultiLanguageKeywords() {
        let lactose = BuiltInWordGroups.all.first { $0.name == "Lactose/Dairy" }

        // Verify English keywords
        XCTAssertTrue(lactose?.keywords.contains("milk") ?? false)

        // Verify Dutch keywords
        XCTAssertTrue(lactose?.keywords.contains("melk") ?? false)

        // Verify German keywords
        XCTAssertTrue(lactose?.keywords.contains("milch") ?? false)
    }
}
