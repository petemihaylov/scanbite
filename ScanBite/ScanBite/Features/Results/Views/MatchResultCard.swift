import SwiftUI

struct MatchResultCard: View {
    let match: MatchResult

    var body: some View {
        HStack(alignment: .top, spacing: AppSpacing.md) {
            // Severity indicator
            Circle()
                .fill(severityColor)
                .frame(width: 12, height: 12)
                .padding(.top, 4)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(match.ingredient.name)
                    .font(AppFonts.headline)
                    .foregroundColor(AppColors.primaryText)

                HStack {
                    Text("Contains:")
                        .font(AppFonts.caption)
                        .foregroundColor(AppColors.secondaryText)

                    Text(match.matchedKeyword)
                        .font(AppFonts.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(severityColor)
                }

                Text(match.wordGroup.name)
                    .font(AppFonts.caption2)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, 4)
                    .background(severityColor.opacity(0.2))
                    .cornerRadius(AppCornerRadius.small)
            }

            Spacer()
        }
        .padding(AppSpacing.md)
        .background(AppColors.secondaryBackground)
        .cornerRadius(AppCornerRadius.medium)
    }

    private var severityColor: Color {
        switch match.severity {
        case .safe:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .unsafe:
            return AppColors.danger
        }
    }
}
