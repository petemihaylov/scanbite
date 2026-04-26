import Foundation

enum OCRError: Error, LocalizedError {
    case invalidImage
    case noTextFound
    case recognitionFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "The provided image is invalid"
        case .noTextFound:
            return "No text was detected in the image"
        case .recognitionFailed(let error):
            return "Text recognition failed: \(error.localizedDescription)"
        }
    }
}
