import SwiftUI

struct ContentView: View {
    @StateObject private var listViewModel = CocktailListViewModel()
    @State private var selectedTab = 0
    @State private var showOnboarding = !OnboardingService.hasCompleted

    var body: some View {
        Group {
            if showOnboarding {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        showOnboarding = false
                    }
                }
                .transition(.opacity)
            } else {
                mainTabView
                    .transition(.opacity)
            }
        }
        .tint(AppTheme.accent)
        .preferredColorScheme(.dark)
        .onAppear { AppTheme.configureAppearance() }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(viewModel: listViewModel, selectedTab: $selectedTab)
                    .navigationDestination(for: UUID.self) { id in
                        if listViewModel.collection(with: id) != nil {
                            CollectionDetailView(viewModel: listViewModel, collectionId: id)
                        } else {
                            CocktailDetailView(listViewModel: listViewModel, cocktailId: id)
                        }
                    }
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(0)

            NavigationStack {
                CocktailListView(viewModel: listViewModel)
                    .navigationDestination(for: UUID.self) { cocktailId in
                        CocktailDetailView(listViewModel: listViewModel, cocktailId: cocktailId)
                    }
            }
            .tabItem { Label("Cocktails", systemImage: "wineglass.fill") }
            .tag(1)

            NavigationStack {
                PantryMatchView(viewModel: listViewModel)
                    .navigationDestination(for: UUID.self) { cocktailId in
                        CocktailDetailView(listViewModel: listViewModel, cocktailId: cocktailId)
                    }
            }
            .tabItem { Label("Pantry", systemImage: "basket.fill") }
            .tag(2)

            NavigationStack {
                CollectionsListView(viewModel: listViewModel)
                    .navigationDestination(for: UUID.self) { id in
                        if listViewModel.collection(with: id) != nil {
                            CollectionDetailView(viewModel: listViewModel, collectionId: id)
                        } else {
                            CocktailDetailView(listViewModel: listViewModel, cocktailId: id)
                        }
                    }
            }
            .tabItem { Label("Collections", systemImage: "folder.fill") }
            .tag(3)

            NavigationStack {
                ToolsHubView(viewModel: listViewModel)
            }
            .tabItem { Label("More", systemImage: "ellipsis.circle.fill") }
            .tag(4)
        }
    }
}

#Preview {
    ContentView()
}
