import SwiftUI

struct NavigationCell<Label: View>: View {
    let value: UUID
    @ViewBuilder let label: () -> Label

    var body: some View {
        ZStack {
            label()
            NavigationLink(value: value) { EmptyView() }
                .opacity(0)
        }
    }
}

struct QuickStatsBanner: View {
    let total: Int
    let favorites: Int
    let filtered: Int

    var body: some View {
        HStack(spacing: 0) {
            statItem(value: "\(total)", label: "Total", icon: "wineglass")
            divider
            statItem(value: "\(favorites)", label: "Liked", icon: "heart.fill")
            divider
            statItem(value: "\(filtered)", label: "Shown", icon: "line.3.horizontal.decrease")
        }
        .padding(.vertical, 14)
        .cardStyle(elevation: .raised)
        .padding(.horizontal, AppLayout.horizontalPadding)
    }

    private var divider: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.clear, AppTheme.accent.opacity(0.2), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 1, height: 36)
    }

    private func statItem(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(AppTheme.accent)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct ActionTile: View {
    let title: String
    let icon: String
    var isActive: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(isActive ? AppTheme.background : AppTheme.accent)
                .frame(width: 44, height: 44)
                .background {
                    if isActive {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.accent)
                    } else {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(AppTheme.accent.opacity(0.12))
                    }
                }

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .cardStyle(elevation: isActive ? .raised : .flat)
    }
}
