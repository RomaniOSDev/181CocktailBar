import SwiftUI

struct CocktailListView: View {
    @ObservedObject var viewModel: CocktailListViewModel
    @State private var showAddForm = false
    @State private var showTemplates = false

    var body: some View {
        VStack(spacing: 12) {
            SearchField(text: $viewModel.searchText, placeholder: "Search name or ingredients")
                .padding(.horizontal, AppLayout.horizontalPadding)

            if !viewModel.cocktails.isEmpty {
                QuickStatsBanner(
                    total: viewModel.cocktails.count,
                    favorites: viewModel.cocktails.filter(\.isLiked).count,
                    filtered: viewModel.filteredCocktails.count
                )
            }

            FilterChipBar(viewModel: viewModel)

            Group {
                if viewModel.filteredCocktails.isEmpty {
                    emptyState
                } else {
                    cocktailList
                }
            }
        }
        .navigationTitle("My Cocktails")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { filterMenu }
            ToolbarItem(placement: .topBarTrailing) { addMenu }
        }
        .sheet(isPresented: $showAddForm) {
            NavigationStack {
                CocktailFormView { cocktail in
                    viewModel.upsertCocktail(cocktail)
                    showAddForm = false
                }
            }
        }
        .sheet(isPresented: $showTemplates) {
            NavigationStack { RecipeTemplatesView(viewModel: viewModel) }
        }
        .appBackground()
    }

    private var addMenu: some View {
        Menu {
            Button { showAddForm = true } label: {
                Label("New Cocktail", systemImage: "plus")
            }
            Button { showTemplates = true } label: {
                Label("From Template", systemImage: "doc.text")
            }
        } label: {
            Image(systemName: "plus.circle.fill")
                .font(.title3)
                .foregroundStyle(AppTheme.accent)
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker("Tag", selection: $viewModel.tagFilter) {
                Text("All Tags").tag(nil as CocktailTag?)
                ForEach(CocktailTag.allCases) { tag in
                    Text(tag.displayName).tag(Optional(tag))
                }
            }
            if !viewModel.collections.isEmpty {
                Picker("Collection", selection: $viewModel.collectionFilterId) {
                    Text("All Collections").tag(nil as UUID?)
                    ForEach(viewModel.collections) { c in
                        Text(c.name).tag(Optional(c.id))
                    }
                }
            }
            Picker("Sort", selection: $viewModel.sortOption) {
                ForEach(CocktailSortOption.allCases) { o in
                    Text(o.displayName).tag(o)
                }
            }
        } label: {
            Image(systemName: "slider.horizontal.3")
                .foregroundStyle(AppTheme.accent)
        }
    }

    private var cocktailList: some View {
        List {
            ForEach(viewModel.filteredCocktails) { cocktail in
                NavigationCell(value: cocktail.id) {
                    CocktailListCell(cocktail: cocktail, showChevron: true) {
                        viewModel.toggleFavorite(for: cocktail)
                    }
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
            }
            .onDelete(perform: viewModel.deleteCocktail)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private var emptyState: some View {
        EmptyStateView(
            icon: "wineglass",
            title: viewModel.cocktails.isEmpty ? "No cocktails yet" : "No matching cocktails",
            subtitle: viewModel.cocktails.isEmpty
                ? "Tap + to add your first recipe or start from a template"
                : "Try changing your filters or search query",
            actionTitle: viewModel.cocktails.isEmpty ? "Add Cocktail" : nil,
            action: viewModel.cocktails.isEmpty ? { showAddForm = true } : nil
        )
    }
}
