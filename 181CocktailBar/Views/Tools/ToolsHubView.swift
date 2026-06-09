import SwiftUI

struct ToolsHubView: View {
    @ObservedObject var viewModel: CocktailListViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                overviewBanner

                NavigationLink {
                    StatisticsView(viewModel: viewModel)
                } label: {
                    ToolMenuCell(
                        title: "Statistics",
                        subtitle: "Recipes, ratings, and made-it history",
                        icon: "chart.bar.fill"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ShoppingListView(viewModel: viewModel)
                } label: {
                    ToolMenuCell(
                        title: "Shopping List",
                        subtitle: "Ingredients to buy for selected cocktails",
                        icon: "cart.fill",
                        badge: viewModel.shoppingListItems.isEmpty ? nil : "\(viewModel.shoppingListItems.count)"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    ImportExportView(viewModel: viewModel)
                } label: {
                    ToolMenuCell(
                        title: "Backup",
                        subtitle: "Export or import your recipes as JSON",
                        icon: "arrow.up.arrow.down.circle.fill"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    RecipeTemplatesView(viewModel: viewModel)
                } label: {
                    ToolMenuCell(
                        title: "Templates",
                        subtitle: "Classic recipes ready to customize",
                        icon: "doc.text.fill",
                        badge: "\(RecipeTemplateService.templates.count)"
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    SettingsView()
                } label: {
                    ToolMenuCell(
                        title: "Settings",
                        subtitle: "Rate us, privacy and terms",
                        icon: "gearshape.fill"
                    )
                }
                .buttonStyle(.plain)
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
        .navigationTitle("More")
        .navigationBarTitleDisplayMode(.large)
        .appBackground()
    }

    private var overviewBanner: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Your Bar")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.accent)
                Text("\(viewModel.cocktails.count) recipes saved")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("\(viewModel.collections.count) collections · \(viewModel.statistics.totalMadeIt) times made")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
            Image(systemName: "sparkles")
                .font(.largeTitle)
                .foregroundStyle(AppTheme.accent.opacity(0.5))
        }
        .padding(18)
        .cardStyle(elevation: .prominent)
        .overlay {
            RoundedRectangle(cornerRadius: AppLayout.cardRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.accent.opacity(0.10), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .allowsHitTesting(false)
        }
    }
}
