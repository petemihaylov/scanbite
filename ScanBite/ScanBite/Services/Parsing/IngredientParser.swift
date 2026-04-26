import Foundation

protocol IngredientParserProtocol {
    func parse(text: String) -> [Ingredient]
    func match(ingredients: [Ingredient], against wordGroups: [WordGroup]) -> [MatchResult]
}

final class IngredientParser: IngredientParserProtocol {
    func parse(text: String) -> [Ingredient] {
        guard !text.isEmpty else { return [] }

        // Split by commas and semicolons
        let components = text.components(separatedBy: CharacterSet(charactersIn: ",;"))

        return components
            .enumerated()
            .map { index, component in
                let trimmed = component.trimmingCharacters(in: .whitespacesAndNewlines)
                return Ingredient(
                    id: UUID(),
                    name: trimmed,
                    normalizedName: trimmed.lowercased(),
                    position: index
                )
            }
            .filter { !$0.name.isEmpty }
    }

    func match(ingredients: [Ingredient], against wordGroups: [WordGroup]) -> [MatchResult] {
        var matches: [MatchResult] = []

        for ingredient in ingredients {
            for wordGroup in wordGroups {
                for keyword in wordGroup.keywords {
                    if ingredient.normalizedName.contains(keyword.lowercased()) {
                        let match = MatchResult(
                            id: UUID(),
                            ingredient: ingredient,
                            matchedKeyword: keyword,
                            wordGroup: wordGroup
                        )
                        matches.append(match)
                        break // Only match once per word group per ingredient
                    }
                }
            }
        }

        return matches
    }
}
