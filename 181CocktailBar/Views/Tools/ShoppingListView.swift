import SwiftUI

struct ShoppingListView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var showPicker = false
    @State private var checkedItems: Set<String> = []

    var body: some View {
        Group {
            if viewModel.shoppingListCocktailIds.isEmpty {
                EmptyStateView(
                    icon: "cart",
                    title: "Shopping list is empty",
                    subtitle: "Select cocktails to build your bar checklist",
                    actionTitle: "Add Cocktails",
                    action: { showPicker = true }
                )
            } else {
                listContent
            }
        }
        .navigationTitle("Shopping List")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { showPicker = true } label: {
                    Label("Add", systemImage: "plus")
                        .foregroundStyle(AppTheme.accent)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Clear") { viewModel.clearShoppingList() }
                    .foregroundStyle(AppTheme.danger)
            }
        }
        .sheet(isPresented: $showPicker) {
            ShoppingListPickerSheet(viewModel: viewModel)
        }
        .appBackground()
    }

    private var listContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SectionHeaderView(
                    title: "Selected Cocktails",
                    count: selectedCocktails.count
                )

                LazyVStack(spacing: 10) {
                    ForEach(selectedCocktails) { cocktail in
                        HStack(spacing: 12) {
                            CocktailThumbnailView(
                                imageData: cocktail.imageData,
                                strength: cocktail.strength,
                                size: 44
                            )
                            Text(cocktail.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.textPrimary)
                            Spacer()
                            Button {
                                viewModel.toggleShoppingList(cocktailId: cocktail.id)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppTheme.danger.opacity(0.8))
                            }
                        }
                        .padding(12)
                        .cardStyle(accentEdge: true, strength: cocktail.strength)
                    }
                }
                .padding(.horizontal, AppLayout.horizontalPadding)

                SectionHeaderView(
                    title: "Ingredients to Buy",
                    count: viewModel.shoppingListItems.count
                )

                LazyVStack(spacing: 8) {
                    ForEach(viewModel.shoppingListItems, id: \.self) { item in
                        IngredientListCell(
                            text: item,
                            isChecked: Binding(
                                get: { checkedItems.contains(item) },
                                set: { checked in
                                    if checked { checkedItems.insert(item) }
                                    else { checkedItems.remove(item) }
                                }
                            )
                        )
                    }
                }
                .padding(.horizontal, AppLayout.horizontalPadding)
            }
            .padding(.bottom, 24)
        }
    }

    private var selectedCocktails: [CocktailModel] {
        viewModel.shoppingListCocktailIds.compactMap { viewModel.cocktail(with: $0) }
    }
}

struct ShoppingListPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CocktailListViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.cocktails) { cocktail in
                        let isSelected = viewModel.shoppingListCocktailIds.contains(cocktail.id)
                        Button {
                            viewModel.toggleShoppingList(cocktailId: cocktail.id)
                        } label: {
                            CocktailSelectionCell(cocktail: cocktail, isSelected: isSelected)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(AppLayout.horizontalPadding)
            }
            .appBackground()
            .navigationTitle("Select Cocktails")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
    }
}
