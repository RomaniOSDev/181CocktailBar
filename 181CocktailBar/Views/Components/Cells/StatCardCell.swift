import SwiftUI

struct StatCardCell: View {
    let title: String
    let value: String
    let icon: String
    var highlight: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .iconCircle(size: 50, filled: highlight)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(AppTheme.textSecondary)
                Text(value)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(16)
        .cardStyle(
            accentEdge: highlight,
            strength: highlight ? .medium : nil,
            elevation: highlight ? .raised : .flat
        )
    }
}

struct HighlightStatBanner: View {
    let title: String
    let name: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: "trophy.fill")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.accent)

            Text(name)
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)

            Text(detail)
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: AppLayout.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.accent.opacity(0.14), AppTheme.card],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: AppLayout.cardRadius, style: .continuous)
                        .strokeBorder(AppTheme.accent.opacity(0.28), lineWidth: 1)
                }
        }
        .shadow(color: AppTheme.background.opacity(0.45), radius: 5, y: 3)
    }
}
