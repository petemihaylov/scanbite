import Foundation

struct MatchResult: Identifiable, Equatable {
    let id: UUID
    let ingredient: Ingredient
    let matchedKeyword: String
    let wordGroup: WordGroup

    var severity: WordGroup.Severity {
        wordGroup.severity
    }
}
