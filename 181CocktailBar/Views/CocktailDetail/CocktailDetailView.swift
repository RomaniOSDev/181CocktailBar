import SwiftUI

struct CocktailDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var listViewModel: CocktailListViewModel
    let cocktailId: UUID

    @State private var showEditForm = false
    @State private var showDeleteAlert = false
    @State private var showPortionCalculator = false
    @State private var checkedIngredients: Set<String> = []

    private var cocktail: CocktailModel? {
        listViewModel.cocktail(with: cocktailId)
    }

    var body: some View {
        Group {
            if let cocktail { detailContent(for: cocktail) }
            else {
                EmptyStateView(icon: "questionmark.circle", title: "Not found", subtitle: "This cocktail may have been deleted")
            }
        }
        .appBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if cocktail != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { showEditForm = true } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                        Button {
                            listViewModel.duplicateCocktail(id: cocktailId)
                        } label: {
                            Label("Duplicate", systemImage: "doc.on.doc")
                        }
                        Button(role: .destructive) { showDeleteAlert = true } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .font(.title3)
                            .foregroundStyle(AppTheme.accent)
                    }
                }
            }
        }
        .sheet(isPresented: $showEditForm) {
            if let cocktail {
                NavigationStack {
                    CocktailFormView(cocktail: cocktail) { listViewModel.upsertCocktail($0) }
                }
            }
        }
        .alert("Delete Cocktail?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                listViewModel.deleteCocktail(id: cocktailId)
                dismiss()
            }
        } message: {
            Text("This action cannot be undone.")
        }
    }

    @ViewBuilder
    private func detailContent(for cocktail: CocktailModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                CocktailImageView(imageData: cocktail.imageData, strength: cocktail.strength)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(cocktail.name)
                                .font(.title.weight(.bold))
                                .foregroundStyle(AppTheme.textPrimary)
                            StrengthIndicatorView(strength: cocktail.strength, showLabel: true, iconSize: 16)
                            StarRatingView(rating: cocktail.rating)
                            TagBadgesView(tags: cocktail.tags)
                        }
                        Spacer()
                        Button { listViewModel.toggleFavorite(for: cocktail) } label: {
                            Image(systemName: cocktail.isLiked ? "heart.fill" : "heart")
                                .font(.title)
                                .foregroundStyle(AppTheme.accent)
                                .padding(10)
                                .background(AppTheme.card)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                madeItCard(for: cocktail)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ShareLink(item: cocktail.shareText) {
                        ActionTile(title: "Share", icon: "square.and.arrow.up")
                    }
                    Button {
                        listViewModel.toggleShoppingList(cocktailId: cocktail.id)
                    } label: {
                        ActionTile(
                            title: "Shopping",
                            icon: "cart",
                            isActive: listViewModel.shoppingListCocktailIds.contains(cocktail.id)
                        )
                    }
                    Button { showEditForm = true } label: {
                        ActionTile(title: "Edit", icon: "pencil")
                    }
                    Button {
                        listViewModel.duplicateCocktail(id: cocktail.id)
                    } label: {
                        ActionTile(title: "Duplicate", icon: "doc.on.doc")
                    }
                }

                detailSection(title: "Ingredients", icon: "list.bullet") {
                    VStack(alignment: .leading, spacing: 10) {
                        Button {
                            withAnimation { showPortionCalculator.toggle() }
                        } label: {
                            Label(
                                showPortionCalculator ? "Hide Calculator" : "Portion Calculator",
                                systemImage: "plus.forwardslash.minus"
                            )
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.accent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(AppTheme.accent.opacity(0.1))
                            .clipShape(Capsule())
                        }

                        if showPortionCalculator {
                            PortionCalculatorView(ingredients: cocktail.ingredientsList)
                        } else {
                            ForEach(Array(cocktail.ingredientsList.enumerated()), id: \.offset) { index, ingredient in
                                IngredientListCell(
                                    text: ingredient,
                                    index: index + 1,
                                    isChecked: Binding(
                                        get: { checkedIngredients.contains(ingredient) },
                                        set: { checked in
                                            if checked { checkedIngredients.insert(ingredient) }
                                            else { checkedIngredients.remove(ingredient) }
                                        }
                                    )
                                )
                            }
                        }
                    }
                }

                detailSection(title: "Instructions", icon: "list.number") {
                    InstructionStepsView(steps: cocktail.resolvedSteps)
                }

                if !cocktail.notes.isEmpty {
                    detailSection(title: "My Notes", icon: "note.text") {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "quote.opening")
                                .foregroundStyle(AppTheme.accent.opacity(0.6))
                            Text(cocktail.notes)
                                .foregroundStyle(AppTheme.textPrimary)
                                .font(.body)
                                .italic()
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
    }

    private func madeItCard(for cocktail: CocktailModel) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title2)
                .foregroundStyle(AppTheme.accent)
                .iconCircle(size: 48, filled: cocktail.madeItCount > 0)

            VStack(alignment: .leading, spacing: 4) {
                if cocktail.madeItCount > 0 {
                    Text("Made \(cocktail.madeItCount) time\(cocktail.madeItCount == 1 ? "" : "s")")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    if let date = cocktail.lastMadeAt {
                        Text("Last: \(date.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                } else {
                    Text("Haven't made this yet")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }

            Spacer()

            Button { listViewModel.recordMadeIt(id: cocktail.id) } label: {
                Text("Made It")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.background)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background { Capsule().fill(AppTheme.accent) }
                    .clipShape(Capsule())
            }
        }
        .padding(16)
        .cardStyle(accentEdge: true, strength: cocktail.strength, elevation: .raised)
    }

    private func detailSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(AppTheme.accent)
                Text(title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
            }

            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .cardStyle(elevation: .flat)
        }
    }
}
