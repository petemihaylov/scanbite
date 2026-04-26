import Foundation

enum CameraError: Error, LocalizedError {
    case unauthorized
    case sessionSetupFailed
    case captureFailed

    var errorDescription: String? {
        switch self {
        case .unauthorized:
            return "Camera access is not authorized"
        case .sessionSetupFailed:
            return "Failed to setup camera session"
        case .captureFailed:
            return "Failed to capture photo"
        }
    }
}
