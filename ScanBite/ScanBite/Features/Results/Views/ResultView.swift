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

                // All ingredients section - Clean list
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("All Ingredients (\(result.ingredients.count))")
                        .font(AppFonts.title2)
                        .foregroundColor(AppColors.primaryText)
                        .padding(.horizontal)

                    VStack(spacing: AppSpacing.xs) {
                        ForEach(result.ingredients) { ingredient in
                            HStack(alignment: .top, spacing: AppSpacing.sm) {
                                Text("\(ingredient.position + 1).")
                                    .font(AppFonts.caption)
                                    .foregroundColor(AppColors.secondaryText)
                                    .frame(width: 30, alignment: .trailing)

                                HStack(spacing: AppSpacing.xs) {
                                    Circle()
                                        .fill(colorForIngredient(ingredient))
                                        .frame(width: 8, height: 8)

                                    Text(ingredient.name)
                                        .font(AppFonts.body)
                                        .foregroundColor(AppColors.primaryText)
                                }

                                Spacer()

                                // Show matched allergen tag
                                if let match = result.matches.first(where: { $0.ingredient.id == ingredient.id }) {
                                    Text(match.wordGroup.name)
                                        .font(AppFonts.caption2)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, AppSpacing.sm)
                                        .padding(.vertical, 4)
                                        .background(colorForIngredient(ingredient))
                                        .cornerRadius(AppCornerRadius.small)
                                }
                            }
                            .padding(.vertical, AppSpacing.xs)
                            .padding(.horizontal)
                        }
                    }
                    .background(AppColors.secondaryBackground)
                    .cornerRadius(AppCornerRadius.medium)
                    .padding(.horizontal)
                }

                // Raw text (collapsible)
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Raw Text")
                        .font(AppFonts.headline)
                        .foregroundColor(AppColors.secondaryText)
                        .padding(.horizontal)

                    Text(result.rawText)
                        .font(AppFonts.caption)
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

    private func colorForIngredient(_ ingredient: Ingredient) -> Color {
        let match = result.matches.first { $0.ingredient.id == ingredient.id }
        switch match?.severity {
        case .unsafe:
            return AppColors.danger
        case .warning:
            return AppColors.warning
        default:
            return AppColors.success
        }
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
