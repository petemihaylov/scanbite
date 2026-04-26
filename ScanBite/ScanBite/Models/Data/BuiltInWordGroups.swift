import Foundation

struct BuiltInWordGroups {
    static let all: [WordGroup] = {
        guard let url = Bundle.main.url(forResource: "BuiltInAllergens", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let json = try? JSONDecoder().decode([WordGroupJSON].self, from: data) else {
            return []
        }

        return json.map { item in
            // Flatten all language keywords into a single array
            let allKeywords = [
                item.keywords.en,
                item.keywords.nl,
                item.keywords.de
            ].flatMap { $0 }

            return WordGroup(
                id: UUID(),
                name: item.name,
                keywords: allKeywords,
                isBuiltIn: true,
                severity: WordGroup.Severity(rawValue: item.severity) ?? .warning,
                createdAt: Date()
            )
        }
    }()

    private struct WordGroupJSON: Codable {
        let name: String
        let keywords: MultiLanguageKeywords
        let severity: String
    }

    private struct MultiLanguageKeywords: Codable {
        let en: [String]
        let nl: [String]
        let de: [String]
    }
}
