import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @Binding var selectedTab: Int

    @State private var showAddForm = false
    @State private var showTemplates = false

    private var stats: CocktailStatistics { viewModel.statistics }

    private var featuredCocktails: [CocktailModel] {
        let liked = viewModel.cocktails.filter(\.isLiked)
        if !liked.isEmpty { return Array(liked.prefix(8)) }
        return Array(viewModel.cocktails.prefix(8))
    }

    private var spotlightTemplate: RecipeTemplate? {
        let templates = RecipeTemplateService.templates
        guard !templates.isEmpty else { return nil }
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return templates[dayIndex % templates.count]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                HomeHeroBanner(
                    greeting: timeGreeting,
                    subtitle: heroSubtitle,
                    recipeCount: stats.totalCount
                )

                statsRow

                quickActions

                imageWidgets

                if !featuredCocktails.isEmpty {
                    featuredSection
                }

                if let template = spotlightTemplate {
                    templateSection(template)
                }

                if !viewModel.collections.isEmpty {
                    collectionsSection
                }

                if stats.totalCount == 0 {
                    emptyBarCard
                }
            }
            .padding(.horizontal, AppLayout.horizontalPadding)
            .padding(.bottom, 28)
        }
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAddForm = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .sheet(isPresented: $showAddForm) {
            NavigationStack {
                CocktailFormView { viewModel.upsertCocktail($0) }
            }
        }
        .sheet(isPresented: $showTemplates) {
            NavigationStack {
                RecipeTemplatesView(viewModel: viewModel)
            }
        }
        .appBackground()
    }

    // MARK: - Sections

    private var statsRow: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
            HomeStatWidget(
                value: "\(stats.totalCount)",
                label: "Recipes",
                icon: "wineglass.fill"
            )
            HomeStatWidget(
                value: "\(stats.favoriteCount)",
                label: "Favorites",
                icon: "heart.fill",
                tint: AppTheme.danger
            )
            HomeStatWidget(
                value: stats.totalCount > 0 ? String(format: "%.1f", stats.averageRating) : "—",
                label: "Avg Rating",
                icon: "star.fill"
            )
            HomeStatWidget(
                value: "\(viewModel.pantryMatchCocktails.count)",
                label: "Pantry Match",
                icon: "sparkles",
                tint: AppTheme.strengthLight
            )
        }
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Quick Actions")

            HStack(spacing: 8) {
                Button { showAddForm = true } label: {
                    HomeQuickAction(title: "New Recipe", icon: "plus", filled: true)
                }
                .buttonStyle(.plain)

                Button { selectedTab = 2 } label: {
                    HomeQuickAction(title: "Pantry", icon: "basket.fill")
                }
                .buttonStyle(.plain)

                Button { showTemplates = true } label: {
                    HomeQuickAction(title: "Templates", icon: "doc.text.fill")
                }
                .buttonStyle(.plain)

                Button { selectedTab = 4 } label: {
                    HomeQuickAction(title: "Shopping", icon: "cart.fill")
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .cardStyle(elevation: .raised)
        }
    }

    private var imageWidgets: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Explore")

            VStack(spacing: 12) {
                Button { selectedTab = 1 } label: {
                    HomeImageWidget(
                        imageName: "widget_recipes",
                        title: "My Recipes",
                        subtitle: "Browse, search and filter your collection",
                        badge: stats.totalCount > 0 ? "\(stats.totalCount)" : nil,
                        icon: "wineglass.fill"
                    )
                }
                .buttonStyle(.plain)

                HStack(spacing: 12) {
                    Button { selectedTab = 2 } label: {
                        HomeImageWidget(
                            imageName: "widget_pantry",
                            title: "Pantry",
                            subtitle: "\(viewModel.pantryIngredients.count) ingredients",
                            badge: viewModel.pantryMatchCocktails.count > 0
                                ? "\(viewModel.pantryMatchCocktails.count)"
                                : nil,
                            icon: "basket.fill"
                        )
                    }
                    .buttonStyle(.plain)
                }

                if !viewModel.collections.isEmpty {
                    Button { selectedTab = 3 } label: {
                        HomeImageWidget(
                            imageName: "widget_collections",
                            title: "Collections",
                            subtitle: "\(viewModel.collections.count) menus ready",
                            badge: "\(viewModel.collections.count)",
                            icon: "folder.fill"
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: viewModel.cocktails.contains(where: \.isLiked) ? "Favorites" : "Recent",
                count: featuredCocktails.count
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(featuredCocktails) { cocktail in
                        NavigationLink(value: cocktail.id) {
                            HomeFeaturedCard(cocktail: cocktail) {
                                viewModel.toggleFavorite(for: cocktail)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 2)
            }
        }
    }

    private func templateSection(_ template: RecipeTemplate) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Today's Pick")

            Button { showTemplates = true } label: {
                HomeTemplateSpotlight(template: template)
            }
            .buttonStyle(.plain)
        }
    }

    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(title: "Your Menus", count: viewModel.collections.count)

            VStack(spacing: 10) {
                ForEach(viewModel.collections.prefix(3)) { collection in
                    NavigationLink(value: collection.id) {
                        HomeCollectionWidget(
                            collection: collection,
                            cocktails: viewModel.cocktails(in: collection)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var emptyBarCard: some View {
        VStack(spacing: 16) {
            Image("widget_recipes")
                .resizable()
                .scaledToFill()
                .frame(height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 16))

            Text("Start building your bar")
                .font(.headline)
                .foregroundStyle(AppTheme.textPrimary)

            Text("Add your first cocktail or pick a classic template")
                .font(.subheadline)
                .foregroundStyle(AppTheme.textSecondary)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button { showAddForm = true } label: {
                    Text("Add Recipe")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.background)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(AppTheme.accent)
                        .clipShape(Capsule())
                }

                Button { showTemplates = true } label: {
                    Text("Templates")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(AppTheme.accent)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(AppTheme.accent.opacity(0.12))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(18)
        .cardStyle(elevation: .raised)
    }

    // MARK: - Helpers

    private var timeGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Good Night"
        }
    }

    private var heroSubtitle: String {
        if stats.totalMadeIt > 0 {
            return "You've made \(stats.totalMadeIt) cocktails — keep mixing!"
        }
        if stats.totalCount > 0 {
            return "Ready to craft something special?"
        }
        return "Your personal cocktail companion"
    }
}
