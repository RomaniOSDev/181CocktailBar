import SwiftUI

struct CollectionsListView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var showNewCollection = false
    @State private var newCollectionName = ""

    var body: some View {
        Group {
            if viewModel.collections.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: AppLayout.cellSpacing) {
                        ForEach(viewModel.collections) { collection in
                            NavigationCell(value: collection.id) {
                                CollectionListCell(
                                    collection: collection,
                                    previewCocktails: viewModel.cocktails(in: collection)
                                )
                            }
                        }
                    }
                    .padding(AppLayout.horizontalPadding)
                    .padding(.bottom, 24)
                }
            }
        }
        .navigationTitle("Collections")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNewCollection = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .alert("New Collection", isPresented: $showNewCollection) {
            TextField("Collection name", text: $newCollectionName)
            Button("Cancel", role: .cancel) { newCollectionName = "" }
            Button("Create") {
                let name = newCollectionName.trimmingCharacters(in: .whitespaces)
                guard !name.isEmpty else { return }
                viewModel.upsertCollection(CocktailCollection(name: name))
                newCollectionName = ""
            }
        } message: {
            Text("e.g. Summer Party, Date Night")
        }
        .appBackground()
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "folder",
            title: "No collections yet",
            subtitle: "Group cocktails into menus for parties, dates, or seasons",
            actionTitle: "Create Collection",
            action: { showNewCollection = true }
        )
    }
}

struct CollectionDetailView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    let collectionId: UUID

    @State private var showAddCocktails = false

    private var collection: CocktailCollection? {
        viewModel.collection(with: collectionId)
    }

    var body: some View {
        Group {
            if let collection {
                let cocktails = viewModel.cocktails(in: collection)
                if cocktails.isEmpty {
                    EmptyStateView(
                        icon: "tray",
                        title: "Empty collection",
                        subtitle: "Add cocktails to build your menu",
                        actionTitle: "Add Cocktails",
                        action: { showAddCocktails = true }
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: AppLayout.cellSpacing) {
                            collectionHeader(collection, count: cocktails.count)
                            ForEach(cocktails) { cocktail in
                                NavigationCell(value: cocktail.id) {
                                    CocktailListCell(cocktail: cocktail, showChevron: true) {
                                        viewModel.toggleFavorite(for: cocktail)
                                    }
                                }
                            }
                        }
                        .padding(AppLayout.horizontalPadding)
                        .padding(.bottom, 24)
                    }
                }
            } else {
                EmptyStateView(icon: "folder.badge.questionmark", title: "Not found", subtitle: "Collection may have been deleted")
            }
        }
        .navigationTitle(collection?.name ?? "Collection")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAddCocktails = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .sheet(isPresented: $showAddCocktails) {
            AddToCollectionSheet(viewModel: viewModel, collectionId: collectionId)
        }
        .appBackground()
    }

    private func collectionHeader(_ collection: CocktailCollection, count: Int) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "folder.fill")
                .iconCircle(size: 50, filled: true)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(count) cocktails")
                    .font(.headline)
                    .foregroundStyle(AppTheme.textPrimary)
                Text("Created \(collection.createdAt.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(AppTheme.textSecondary)
            }
            Spacer()
        }
        .padding(16)
        .cardStyle(elevation: .raised)
    }
}

struct AddToCollectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: CocktailListViewModel
    let collectionId: UUID

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(viewModel.cocktails) { cocktail in
                        let isIn = viewModel.collection(with: collectionId)?
                            .cocktailIds.contains(cocktail.id) ?? false
                        Button {
                            viewModel.toggleCocktailInCollection(
                                cocktailId: cocktail.id,
                                collectionId: collectionId
                            )
                        } label: {
                            CocktailSelectionCell(cocktail: cocktail, isSelected: isIn)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(AppLayout.horizontalPadding)
            }
            .appBackground()
            .navigationTitle("Add Cocktails")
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
