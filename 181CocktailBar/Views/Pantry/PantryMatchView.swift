import SwiftUI

struct PantryMatchView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var customIngredient = ""

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                SearchField(text: $customIngredient, placeholder: "Add ingredient (e.g. gin)")
                Button {
                    addCustom()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(AppTheme.accent)
                }
                .disabled(customIngredient.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.horizontal, AppLayout.horizontalPadding)

            if viewModel.pantryIngredients.isEmpty {
                emptyPantry
            } else {
                pantryContent
            }
        }
        .navigationTitle("Pantry")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if !viewModel.pantryIngredients.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear") { viewModel.clearPantry() }
                        .foregroundStyle(AppTheme.danger)
                }
            }
        }
        .appBackground()
    }

    private var pantryContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                matchBanner

                SectionHeaderView(
                    title: "Your Ingredients",
                    count: viewModel.pantryIngredients.count
                )

                FlowLayout(spacing: 8) {
                    ForEach(Array(viewModel.pantryIngredients).sorted(), id: \.self) { item in
                        PantryChipCell(title: item, isActive: true, showsRemove: true) {
                            viewModel.togglePantryIngredient(item)
                        }
                    }
                }
                .padding(.horizontal, AppLayout.horizontalPadding)

                if !suggestedIngredients.isEmpty {
                    SectionHeaderView(title: "Quick Add")
                    FlowLayout(spacing: 8) {
                        ForEach(suggestedIngredients, id: \.self) { item in
                            PantryChipCell(title: item, isActive: false, showsRemove: false) {
                                viewModel.togglePantryIngredient(item)
                            }
                        }
                    }
                    .padding(.horizontal, AppLayout.horizontalPadding)
                }

                SectionHeaderView(
                    title: "You Can Make",
                    count: viewModel.pantryMatchCocktails.count
                )

                if viewModel.pantryMatchCocktails.isEmpty {
                    Text("No matching cocktails — add more ingredients")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(.horizontal, AppLayout.horizontalPadding)
                } else {
                    LazyVStack(spacing: AppLayout.cellSpacing) {
                        ForEach(viewModel.pantryMatchCocktails) { cocktail in
                            NavigationCell(value: cocktail.id) {
                                CocktailListCell(cocktail: cocktail, showChevron: true) {
                                    viewModel.toggleFavorite(for: cocktail)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, AppLayout.horizontalPadding)
                }
            }
            .padding(.bottom, 24)
        }
    }

    private var matchBanner: some View {
        HStack(spacing: 14) {
            Image(systemName: "sparkles")
                .iconCircle(size: 44, filled: true)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(viewModel.pantryMatchCocktails.count) recipes available")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Based on \(viewModel.pantryIngredients.count) ingredients")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .cardStyle(accentEdge: true, strength: .medium, elevation: .raised)
        .padding(.horizontal, AppLayout.horizontalPadding)
    }

    private var suggestedIngredients: [String] {
        viewModel.allKnownIngredients
            .filter { !viewModel.pantryIngredients.contains($0) }
            .prefix(16)
            .map { $0 }
    }

    private var emptyPantry: some View {
        EmptyStateView(
            icon: "basket",
            title: "What's in your bar?",
            subtitle: "Add ingredients to discover cocktails you can make right now"
        )
    }

    private func addCustom() {
        viewModel.addCustomPantryIngredient(customIngredient)
        customIngredient = ""
    }
}
