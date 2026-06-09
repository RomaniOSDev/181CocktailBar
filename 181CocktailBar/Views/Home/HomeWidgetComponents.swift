import SwiftUI

// MARK: - Hero Banner

struct HomeHeroBanner: View {
    let greeting: String
    let subtitle: String
    let recipeCount: Int

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image("home_hero")
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()

            LinearGradient(
                colors: [.clear, AppTheme.background.opacity(0.5), AppTheme.background.opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(greeting)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
                HStack(spacing: 6) {
                    Image(systemName: "wineglass.fill")
                        .font(.caption)
                    Text("\(recipeCount) recipes in your bar")
                        .font(.caption.weight(.semibold))
                }
                .foregroundStyle(AppTheme.background)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background { Capsule().fill(AppTheme.accent) }
                .clipShape(Capsule())
            }
            .padding(18)
        }
        .frame(height: 200)
        .heroFrame()
    }
}

// MARK: - Stat Widget

struct HomeStatWidget: View {
    let value: String
    let label: String
    let icon: String
    var tint: Color = AppTheme.accent

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(tint.opacity(0.14))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(tint.opacity(0.2), lineWidth: 1)
                        }
                }

            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(label)
                .font(.caption2)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 6)
        .cardStyle(elevation: .raised)
    }
}

// MARK: - Image Widget

struct HomeImageWidget: View {
    let imageName: String
    let title: String
    let subtitle: String
    let badge: String?
    let icon: String

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity)
                .frame(height: 150)
                .clipped()

            LinearGradient(
                colors: [.clear, AppTheme.background.opacity(0.88)],
                startPoint: .center,
                endPoint: .bottom
            )

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: icon)
                            .font(.caption.weight(.bold))
                        Text(title)
                            .font(.headline.weight(.bold))
                    }
                    .foregroundStyle(AppTheme.textPrimary)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                        .lineLimit(2)
                }

                Spacer()

                if let badge {
                    Text(badge)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.background)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background { Capsule().fill(AppTheme.accent) }
                        .clipShape(Capsule())
                }

                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.accent)
            }
            .padding(14)
        }
        .frame(height: 150)
        .heroFrame(radius: 16)
    }
}

// MARK: - Quick Action

struct HomeQuickAction: View {
    let title: String
    let icon: String
    var filled: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(filled ? AppTheme.background : AppTheme.accent)
                .frame(width: 50, height: 50)
                .background {
                    if filled {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppTheme.accent)
                    } else {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppTheme.accent.opacity(0.12))
                            .overlay {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(AppTheme.accent.opacity(0.2), lineWidth: 1)
                            }
                    }
                }

            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Featured Cocktail Card

struct HomeFeaturedCard: View {
    let cocktail: CocktailModel
    var onFavorite: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                Group {
                    if let data = cocktail.imageData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image("widget_recipes")
                            .resizable()
                            .scaledToFill()
                    }
                }
                .frame(width: 160, height: 120)
                .clipped()

                LinearGradient(
                    colors: [.clear, AppTheme.background.opacity(0.55)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(width: 160, height: 120)

                Button(action: onFavorite) {
                    Image(systemName: cocktail.isLiked ? "heart.fill" : "heart")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(cocktail.isLiked ? AppTheme.accent : AppTheme.textPrimary)
                        .padding(6)
                        .background(AppTheme.background.opacity(0.7))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(cocktail.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    StrengthIndicatorView(strength: cocktail.strength, iconSize: 10)
                    StarRatingView(rating: cocktail.rating)
                }

                if cocktail.madeItCount > 0 {
                    Text("Made \(cocktail.madeItCount)×")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .padding(10)
            .frame(width: 160, alignment: .leading)
            .background { AppTheme.card }
        }
        .frame(width: 160)
        .cardStyle(accentEdge: true, strength: cocktail.strength, elevation: .flat, radius: 16)
    }
}

// MARK: - Template Spotlight

struct HomeTemplateSpotlight: View {
    let template: RecipeTemplate

    var body: some View {
        HStack(spacing: 14) {
            Image("widget_recipes")
                .resizable()
                .scaledToFill()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(AppTheme.cardBorder, lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text("Try a Template")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
                Text(template.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                HStack(spacing: 8) {
                    StrengthIndicatorView(strength: template.strength, iconSize: 11)
                    StarRatingView(rating: template.rating)
                }
            }

            Spacer()

            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(AppTheme.accent)
        }
        .padding(14)
        .cardStyle(accentEdge: true, strength: template.strength, elevation: .raised)
    }
}

// MARK: - Collection Mini Widget

struct HomeCollectionWidget: View {
    let collection: CocktailCollection
    let cocktails: [CocktailModel]

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Image("widget_collections")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Text("\(collection.cocktailIds.count)")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AppTheme.background)
                    .padding(5)
                    .background { Circle().fill(AppTheme.accent) }
                    .offset(x: 18, y: -18)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(collection.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                    .lineLimit(1)
                Text(cocktails.prefix(2).map(\.name).joined(separator: ", "))
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.textSecondary.opacity(0.5))
        }
        .padding(12)
        .cardStyle(elevation: .flat)
    }
}
