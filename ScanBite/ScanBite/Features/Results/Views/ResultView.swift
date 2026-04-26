import SwiftUI

struct ResultView: View {
    let result: ScanResult
    let onRescan: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: AppSpacing.lg) {
                // Status header
                StatusCard(
                    status: result.overallStatus,
                    matchCount: result.matches.count
                )
                .padding(.horizontal)

                // Matches section
                if !result.matches.isEmpty {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Detected Concerns")
                            .font(AppFonts.title2)
                            .foregroundColor(AppColors.primaryText)
                            .padding(.horizontal)

                        ForEach(groupedMatches, id: \.severity) { group in
                            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                                Text(group.title)
                                    .font(AppFonts.headline)
                                    .foregroundColor(AppColors.secondaryText)
                                    .padding(.horizontal)

                                ForEach(group.matches) { match in
                                    MatchResultCard(match: match)
                                        .padding(.horizontal)
                                }
                            }
                        }
                    }
                }

                // All ingredients section
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("All Ingredients (\(result.ingredients.count))")
                        .font(AppFonts.title2)
                        .foregroundColor(AppColors.primaryText)
                        .padding(.horizontal)

                    Text(result.rawText)
                        .font(AppFonts.body)
                        .foregroundColor(AppColors.secondaryText)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(AppColors.tertiaryBackground)
                        .cornerRadius(AppCornerRadius.medium)
                        .padding(.horizontal)
                }

                // Rescan button
                PrimaryButton(title: "Scan Another Product") {
                    onRescan()
                }
                .padding()
            }
            .padding(.vertical)
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var groupedMatches: [(severity: WordGroup.Severity, title: String, matches: [MatchResult])] {
        let unsafeMatches = result.matches.filter { $0.severity == .unsafe }
        let warningMatches = result.matches.filter { $0.severity == .warning }

        var groups: [(WordGroup.Severity, String, [MatchResult])] = []

        if !unsafeMatches.isEmpty {
            groups.append((.unsafe, "Allergens", unsafeMatches))
        }
        if !warningMatches.isEmpty {
            groups.append((.warning, "Warnings", warningMatches))
        }

        return groups
    }
}

#Preview {
    NavigationStack {
        ResultView(
            result: ScanResult(
                id: UUID(),
                rawText: "water, wheat flour, milk, salt",
                ingredients: [
                    Ingredient(id: UUID(), name: "water", normalizedName: "water", position: 0),
                    Ingredient(id: UUID(), name: "wheat flour", normalizedName: "wheat flour", position: 1),
                    Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 2),
                    Ingredient(id: UUID(), name: "salt", normalizedName: "salt", position: 3)
                ],
                matches: [
                    MatchResult(
                        id: UUID(),
                        ingredient: Ingredient(id: UUID(), name: "wheat flour", normalizedName: "wheat flour", position: 1),
                        matchedKeyword: "wheat",
                        wordGroup: WordGroup(id: UUID(), name: "Gluten", keywords: ["wheat"], isBuiltIn: true, severity: .unsafe, createdAt: Date())
                    ),
                    MatchResult(
                        id: UUID(),
                        ingredient: Ingredient(id: UUID(), name: "milk", normalizedName: "milk", position: 2),
                        matchedKeyword: "milk",
                        wordGroup: WordGroup(id: UUID(), name: "Lactose", keywords: ["milk"], isBuiltIn: true, severity: .warning, createdAt: Date())
                    )
                ],
                overallStatus: .unsafe(count: 1),
                scannedAt: Date()
            ),
            onRescan: {}
        )
    }
}
