import SwiftUI

struct FilterChip: View {
    let title: String
    let icon: String?
    let isSelected: Bool
    let action: () -> Void

    init(_ title: String, icon: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .foregroundStyle(isSelected ? AppTheme.background : AppTheme.textSecondary)
            .background {
                if isSelected {
                    Capsule().fill(AppTheme.accent)
                } else {
                    Capsule()
                        .fill(AppTheme.cardGradient)
                        .overlay {
                            Capsule().strokeBorder(AppTheme.accent.opacity(0.15), lineWidth: 1)
                        }
                }
            }
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct FilterChipBar: View {
    @ObservedObject var viewModel: CocktailListViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip("All", icon: "square.grid.2x2", isSelected: viewModel.favoriteFilter == .all) {
                    viewModel.favoriteFilter = .all
                }
                FilterChip("Favorites", icon: "heart.fill", isSelected: viewModel.favoriteFilter == .favorites) {
                    viewModel.favoriteFilter = .favorites
                }

                Rectangle()
                    .fill(AppTheme.accent.opacity(0.15))
                    .frame(width: 1, height: 20)

                ForEach(StrengthFilterOption.allCases.filter { $0 != .all }) { option in
                    FilterChip(option.displayName, isSelected: viewModel.strengthFilter == option) {
                        viewModel.strengthFilter = viewModel.strengthFilter == option ? .all : option
                    }
                }

                if let tag = viewModel.tagFilter {
                    FilterChip(tag.displayName, icon: tag.iconName, isSelected: true) {
                        viewModel.tagFilter = nil
                    }
                }
            }
            .padding(.horizontal, AppLayout.horizontalPadding)
        }
    }
}
