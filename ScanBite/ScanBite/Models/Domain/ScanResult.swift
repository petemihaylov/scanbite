import Foundation

struct ScanResult: Identifiable, Equatable {
    let id: UUID
    let rawText: String
    let ingredients: [Ingredient]
    let matches: [MatchResult]
    let overallStatus: ScanStatus
    let scannedAt: Date

    enum ScanStatus: Equatable {
        case safe
        case warning(count: Int)
        case unsafe(count: Int)
    }
}
