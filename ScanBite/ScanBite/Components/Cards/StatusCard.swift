import SwiftUI

struct StatusCard: View {
    let status: ScanResult.ScanStatus
    let matchCount: Int

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: iconName)
                .font(.system(size: 40))
                .foregroundColor(statusColor)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(statusTitle)
                    .font(AppFonts.title2)
                    .foregroundColor(AppColors.primaryText)

                Text(statusMessage)
                    .font(AppFonts.body)
                    .foregroundColor(AppColors.secondaryText)
            }

            Spacer()
        }
        .padding(AppSpacing.lg)
        .background(AppColors.secondaryBackground)
        .cornerRadius(AppCornerRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AppCornerRadius.large)
                .stroke(statusColor, lineWidth: 2)
        )
    }

    private var iconName: String {
        switch status {
        case .safe:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .unsafe:
            return "xmark.circle.fill"
        }
    }

    private var statusColor: Color {
        switch status {
        case .safe:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .unsafe:
            return AppColors.danger
        }
    }

    private var statusTitle: String {
        switch status {
        case .safe:
            return "Safe"
        case .warning:
            return "Warning"
        case .unsafe:
            return "Not Recommended"
        }
    }

    private var statusMessage: String {
        switch status {
        case .safe:
            return "No allergens detected"
        case .warning(let count):
            return "\(count) potential concern\(count == 1 ? "" : "s") found"
        case .unsafe(let count):
            return "\(count) allergen\(count == 1 ? "" : "s") detected"
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        StatusCard(status: .safe, matchCount: 0)
        StatusCard(status: .warning(count: 2), matchCount: 2)
        StatusCard(status: .unsafe(count: 1), matchCount: 1)
    }
    .padding()
}
