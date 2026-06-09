import SwiftUI

struct CollectionListCell: View {
    let collection: CocktailCollection
    let previewCocktails: [CocktailModel]

    var body: some View {
        HStack(spacing: 14) {
            collectionPreview

            VStack(alignment: .leading, spacing: 6) {
                Text(collection.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    Image(systemName: "wineglass")
                        .font(.caption2)
                    Text("\(collection.cocktailIds.count) cocktail\(collection.cocktailIds.count == 1 ? "" : "s")")
                        .font(.caption)
                }
                .foregroundStyle(AppTheme.textSecondary)

                Text(collection.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary.opacity(0.7))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.45))
        }
        .padding(14)
        .cardStyle()
    }

    @ViewBuilder
    private var collectionPreview: some View {
        if previewCocktails.isEmpty {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(AppTheme.accent.opacity(0.12))
                    .frame(width: 64, height: 64)
                Image(systemName: "folder.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.accent)
            }
        } else {
            ZStack {
                ForEach(Array(previewCocktails.prefix(3).enumerated()), id: \.element.id) { index, cocktail in
                    CocktailThumbnailView(
                        imageData: cocktail.imageData,
                        strength: cocktail.strength,
                        size: 52
                    )
                    .offset(x: CGFloat(index) * 8, y: CGFloat(index) * -4)
                    .zIndex(Double(3 - index))
                }
            }
            .frame(width: 64, height: 64)
        }
    }
}
