import SwiftUI

struct CocktailSelectionCell: View {
    let cocktail: CocktailModel
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            CocktailThumbnailView(
                imageData: cocktail.imageData,
                strength: cocktail.strength,
                size: 48
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(cocktail.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                StrengthIndicatorView(strength: cocktail.strength, iconSize: 11)
            }

            Spacer()

            ZStack {
                Circle()
                    .stroke(isSelected ? AppTheme.accent : AppTheme.textSecondary.opacity(0.35), lineWidth: 2)
                    .frame(width: 26, height: 26)
                if isSelected {
                    Circle().fill(AppTheme.accent)
                        .frame(width: 26, height: 26)
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.background)
                }
            }
        }
        .padding(12)
        .cardStyle(
            accentEdge: isSelected,
            strength: isSelected ? cocktail.strength : nil,
            elevation: .flat
        )
    }
}
