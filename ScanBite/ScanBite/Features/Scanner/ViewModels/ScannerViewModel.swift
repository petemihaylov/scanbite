import Foundation
import UIKit
import Observation

@Observable
final class ScannerViewModel {
    var scanState: ScanState = .idle
    var currentResult: ScanResult?
    var errorMessage: String?

    let cameraService: CameraServiceProtocol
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
        cameraService: CameraServiceProtocol,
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
