import Foundation

final class ScanResultBuilder {
    func build(rawText: String, ingredients: [Ingredient], matches: [MatchResult]) -> ScanResult {
        let status = determineStatus(from: matches)

        return ScanResult(
            id: UUID(),
            rawText: rawText,
            ingredients: ingredients,
            matches: matches,
            overallStatus: status,
            scannedAt: Date()
        )
    }

    private func determineStatus(from matches: [MatchResult]) -> ScanResult.ScanStatus {
        guard !matches.isEmpty else {
            return .safe
        }

        let unsafeMatches = matches.filter { $0.severity == .unsafe }
        if !unsafeMatches.isEmpty {
            return .unsafe(count: unsafeMatches.count)
        }

        let warningMatches = matches.filter { $0.severity == .warning }
        if !warningMatches.isEmpty {
            return .warning(count: warningMatches.count)
        }

        return .safe
    }
}
