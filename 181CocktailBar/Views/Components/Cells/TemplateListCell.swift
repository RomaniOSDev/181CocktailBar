import SwiftUI

struct TemplateListCell: View {
    let template: RecipeTemplate

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        LinearGradient(
                            colors: [
                                AppTheme.strengthColor(template.strength).opacity(0.3),
                                AppTheme.card
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                Image(systemName: "doc.text.fill")
                    .font(.title3)
                    .foregroundStyle(AppTheme.accent)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(template.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)

                HStack(spacing: 10) {
                    StrengthIndicatorView(strength: template.strength)
                    StarRatingView(rating: template.rating)
                }

                TagBadgesView(tags: template.tags)

                Text("\(template.instructionSteps.count) steps · \(template.ingredients.components(separatedBy: .newlines).filter { !$0.isEmpty }.count) ingredients")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            Image(systemName: "plus.circle.fill")
                .font(.title2)
                .foregroundStyle(AppTheme.accent)
        }
        .padding(14)
        .cardStyle(accentEdge: true, strength: template.strength)
    }
}
