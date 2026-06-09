import SwiftUI

struct ToolMenuCell: View {
    let title: String
    let subtitle: String
    let icon: String
    var badge: String? = nil

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .iconCircle(size: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            if let badge {
                Text(badge)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(AppTheme.background)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background { Capsule().fill(AppTheme.accent) }
                    .clipShape(Capsule())
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.45))
        }
        .padding(16)
        .cardStyle(elevation: .raised)
    }
}
