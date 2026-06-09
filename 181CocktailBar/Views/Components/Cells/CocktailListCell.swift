import SwiftUI

struct CocktailListCell: View {
    let cocktail: CocktailModel
    var showChevron: Bool = false
    var onFavoriteTap: (() -> Void)?

    var body: some View {
        HStack(spacing: 14) {
            CocktailThumbnailView(
                imageData: cocktail.imageData,
                strength: cocktail.strength,
                size: AppLayout.thumbSize
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(cocktail.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 10) {
                    StrengthIndicatorView(strength: cocktail.strength)
                    StarRatingView(rating: cocktail.rating)
                }

                if !cocktail.tags.isEmpty {
                    TagBadgesView(tags: cocktail.tags)
                }

                HStack(spacing: 8) {
                    if cocktail.madeItCount > 0 {
                        MetaBadge(icon: "checkmark.circle.fill", text: "Made \(cocktail.madeItCount)×")
                    }
                    if cocktail.isLiked {
                        MetaBadge(icon: "heart.fill", text: "Favorite", tint: AppTheme.accent)
                    }
                }
            }

            Spacer(minLength: 0)

            VStack(spacing: 10) {
                if let onFavoriteTap {
                    Button(action: onFavoriteTap) {
                        Image(systemName: cocktail.isLiked ? "heart.fill" : "heart")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(cocktail.isLiked ? AppTheme.accent : AppTheme.textSecondary)
                            .frame(width: 36, height: 36)
                            .background(AppTheme.background.opacity(0.4))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }

                if showChevron {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.45))
                }
            }
        }
        .padding(14)
        .cardStyle(accentEdge: true, strength: cocktail.strength)
    }
}

struct MetaBadge: View {
    let icon: String
    let text: String
    var tint: Color = AppTheme.textSecondary

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
            Text(text)
        }
        .font(.caption2.weight(.medium))
        .foregroundStyle(tint)
    }
}

// Backward-compatible alias
typealias CocktailCardView = CocktailListCell
