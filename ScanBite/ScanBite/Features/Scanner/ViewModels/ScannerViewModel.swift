import Foundation
import UIKit
import Observation

@Observable
final class ScannerViewModel {
    var scanState: ScanState = .idle
    var currentResult: ScanResult?
    var errorMessage: String?

    // Real-time scanning state
    var isScanning: Bool = false
    var detectedIngredients: [Ingredient] = []
    var detectedMatches: [MatchResult] = []
    var rawDetectedText: String = ""

    let cameraService: CameraServiceProtocol
    private let ocrService: OCRServiceProtocol
    private let parser: IngredientParserProtocol
    private let resultBuilder: ScanResultBuilder
    private let activeWordGroups: [WordGroup]
    private var scanningTask: Task<Void, Never>?
    private var frameCount: Int = 0
    private var isProcessing: Bool = false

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

            // Start real-time scanning
            startRealtimeScanning()
        } catch {
            scanState = .error(error.localizedDescription)
            errorMessage = error.localizedDescription
        }
    }

    @MainActor
    func startRealtimeScanning() {
        guard !isScanning else { return }
        isScanning = true
        frameCount = 0

        // Start video frame capture - process every 60th frame (~2 seconds at 30fps)
        cameraService.startVideoFrameCapture { [weak self] frame in
            Task { @MainActor in
                await self?.handleVideoFrame(frame)
            }
        }
    }

    @MainActor
    func stopRealtimeScanning() {
        isScanning = false
        scanningTask?.cancel()
        scanningTask = nil
        cameraService.stopVideoFrameCapture()
        frameCount = 0
        isProcessing = false
    }

    @MainActor
    private func handleVideoFrame(_ image: UIImage) async {
        guard isScanning else { return }

        frameCount += 1

        // Process every 60th frame (~2 seconds at 30fps) and only if not already processing
        guard frameCount % 60 == 0, !isProcessing else { return }

        isProcessing = true

        do {
            let rawText = try await ocrService.recognizeText(from: image)

            guard !rawText.isEmpty else {
                isProcessing = false
                return
            }

            rawDetectedText = rawText
            let ingredients = parser.parse(text: rawText)
            let matches = parser.match(ingredients: ingredients, against: activeWordGroups)

            detectedIngredients = ingredients
            detectedMatches = matches
        } catch {
            // Silently continue scanning on errors
        }

        isProcessing = false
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
        detectedIngredients = []
        detectedMatches = []
        rawDetectedText = ""
    }

    @MainActor
    func viewFullResults() {
        guard !detectedIngredients.isEmpty else { return }

        let result = resultBuilder.build(
            rawText: rawDetectedText,
            ingredients: detectedIngredients,
            matches: detectedMatches
        )

        currentResult = result
        scanState = .completed(result)
        stopRealtimeScanning()
    }

    deinit {
        scanningTask?.cancel()
    }
}
