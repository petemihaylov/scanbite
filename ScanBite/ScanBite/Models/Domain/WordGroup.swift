import Foundation

struct WordGroup: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let keywords: [String]
    let isBuiltIn: Bool
    let severity: Severity
    let createdAt: Date

    enum Severity: String, Codable {
        case safe
        case warning
        case unsafe
    }
}
