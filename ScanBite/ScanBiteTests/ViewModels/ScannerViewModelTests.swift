import XCTest
import AVFoundation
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

final class MockCameraService: CameraServiceProtocol {
    var shouldAuthorize: Bool = false
    var didRequestPermission: Bool = false
    var didStartSession: Bool = false
    var captureSession: AVCaptureSession?

    func requestPermission() async -> Bool {
        didRequestPermission = true
        return shouldAuthorize
    }

    func startSession() throws {
        didStartSession = true
    }

    func stopSession() {
        // Mock implementation
    }

    func capturePhoto() async throws -> UIImage {
        return UIImage()
    }

    func getLatestFrame() -> UIImage? {
        return UIImage()
    }

    func startVideoFrameCapture(onFrame: @escaping (UIImage) -> Void) {
        // Mock implementation
    }

    func stopVideoFrameCapture() {
        // Mock implementation
    }
}
