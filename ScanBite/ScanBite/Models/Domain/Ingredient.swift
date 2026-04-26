import Foundation

struct Ingredient: Identifiable, Equatable, Hashable {
    let id: UUID
    let name: String
    let normalizedName: String
    let position: Int
}
