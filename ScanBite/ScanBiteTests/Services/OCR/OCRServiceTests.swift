import XCTest
import UIKit
@testable import ScanBite

final class OCRServiceTests: XCTestCase {
    var ocrService: VisionOCRService!

    override func setUp() {
        super.setUp()
        ocrService = VisionOCRService()
    }

    func testRecognizeTextFromValidImage() async throws {
        // Create test image with text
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
