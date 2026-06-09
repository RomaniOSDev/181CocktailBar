import SwiftUI

struct StatisticsView: View {
    @ObservedObject var viewModel: CocktailListViewModel

    private var stats: CocktailStatistics { viewModel.statistics }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    StatCardCell(title: "Total", value: "\(stats.totalCount)", icon: "wineglass", highlight: true)
                    StatCardCell(title: "Favorites", value: "\(stats.favoriteCount)", icon: "heart.fill")
                    StatCardCell(
                        title: "Avg Rating",
                        value: stats.totalCount > 0 ? String(format: "%.1f", stats.averageRating) : "—",
                        icon: "star.fill"
                    )
                    StatCardCell(
                        title: "Strength",
                        value: stats.mostCommonStrength?.displayName ?? "—",
                        icon: "wineglass.fill"
                    )
                }

                StatCardCell(
                    title: "Total Times Made",
                    value: "\(stats.totalMadeIt)",
                    icon: "checkmark.circle.fill",
                    highlight: stats.totalMadeIt > 0
                )

                if let top = stats.topMadeCocktail {
                    HighlightStatBanner(
                        title: "Most Made Cocktail",
                        name: top.name,
                        detail: "Prepared \(top.madeItCount) times"
                    )
                }
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
        .navigationTitle("Statistics")
        .appBackground()
    }
}
