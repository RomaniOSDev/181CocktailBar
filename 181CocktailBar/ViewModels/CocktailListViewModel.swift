import Combine
import Foundation

enum FavoriteFilter: String, CaseIterable, Identifiable {
    case all
    case favorites

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .all: return "All"
        case .favorites: return "Favorites"
        }
    }
}

enum StrengthFilterOption: String, CaseIterable, Identifiable {
    case all
    case light
    case medium
    case strong

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .all: return "Any Strength"
        case .light: return "Light"
        case .medium: return "Medium"
        case .strong: return "Strong"
        }
    }

    var strength: Strength? {
        switch self {
        case .all: return nil
        case .light: return .light
        case .medium: return .medium
        case .strong: return .strong
        }
    }
}

enum CocktailSortOption: String, CaseIterable, Identifiable {
    case dateAdded
    case name
    case rating
    case strength
    case madeItCount

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .dateAdded: return "Date Added"
        case .name: return "Name (A–Z)"
        case .rating: return "Rating"
        case .strength: return "Strength"
        case .madeItCount: return "Most Made"
        }
    }
}

struct CocktailStatistics {
    let totalCount: Int
    let favoriteCount: Int
    let averageRating: Double
    let mostCommonStrength: Strength?
    let totalMadeIt: Int
    let topMadeCocktail: CocktailModel?
}

@MainActor
final class CocktailListViewModel: ObservableObject {
    @Published private(set) var cocktails: [CocktailModel] = []
    @Published private(set) var collections: [CocktailCollection] = []
    @Published var favoriteFilter: FavoriteFilter = .all
    @Published var strengthFilter: StrengthFilterOption = .all
    @Published var tagFilter: CocktailTag?
    @Published var collectionFilterId: UUID?
    @Published var searchText: String = ""
    @Published var sortOption: CocktailSortOption = .dateAdded
    @Published var pantryIngredients: Set<String> = []
    @Published var shoppingListCocktailIds: Set<UUID> = []
    @Published var importMessage: String?
    @Published var importIsError: Bool = false

    private let storageService: CocktailStorageServiceProtocol
    private let pantryKey = "pantry_ingredients"

    init(storageService: CocktailStorageServiceProtocol = CocktailStorageService()) {
        self.storageService = storageService
        loadAll()
        loadPantry()
    }

    var filteredCocktails: [CocktailModel] {
        sort(cocktails.filter(matchesFilters))
    }

    var pantryMatchCocktails: [CocktailModel] {
        sort(cocktails.filter { $0.matchesPantry(pantryIngredients) })
    }

    var allKnownIngredients: [String] {
        var items = Set<String>()
        for cocktail in cocktails {
            for line in cocktail.ingredientsList {
                let normalized = line.lowercased()
                items.insert(normalized)
                for word in normalized.split(separator: " ") where word.count > 2 {
                    items.insert(String(word))
                }
            }
        }
        return items.sorted()
    }

    var shoppingListItems: [String] {
        var items: [String] = []
        for id in shoppingListCocktailIds {
            guard let cocktail = cocktail(with: id) else { continue }
            items.append(contentsOf: cocktail.ingredientsList)
        }
        return Array(Set(items)).sorted()
    }

    var statistics: CocktailStatistics {
        let total = cocktails.count
        let favorites = cocktails.filter(\.isLiked).count
        let avgRating = total > 0
            ? Double(cocktails.map(\.rating).reduce(0, +)) / Double(total)
            : 0
        let strengthCounts = Dictionary(grouping: cocktails, by: \.strength)
            .mapValues(\.count)
        let mostCommon = strengthCounts.max(by: { $0.value < $1.value })?.key
        let totalMade = cocktails.map(\.madeItCount).reduce(0, +)
        let topMade = cocktails.max(by: { $0.madeItCount < $1.madeItCount })
        return CocktailStatistics(
            totalCount: total,
            favoriteCount: favorites,
            averageRating: avgRating,
            mostCommonStrength: mostCommon,
            totalMadeIt: totalMade,
            topMadeCocktail: (topMade?.madeItCount ?? 0) > 0 ? topMade : nil
        )
    }

    func loadAll() {
        cocktails = storageService.loadCocktails()
            .sorted { $0.createdAt > $1.createdAt }
        collections = storageService.loadCollections()
    }

    func loadCocktails() {
        loadAll()
    }

    func deleteCocktail(at offsets: IndexSet) {
        let idsToDelete = offsets.map { filteredCocktails[$0].id }
        cocktails.removeAll { idsToDelete.contains($0.id) }
        removeCocktailsFromCollections(ids: idsToDelete)
        shoppingListCocktailIds.subtract(idsToDelete)
        persist()
    }

    func deleteCocktail(id: UUID) {
        cocktails.removeAll { $0.id == id }
        removeCocktailsFromCollections(ids: [id])
        shoppingListCocktailIds.remove(id)
        persist()
    }

    func toggleFavorite(for cocktail: CocktailModel) {
        guard let index = cocktails.firstIndex(where: { $0.id == cocktail.id }) else { return }
        cocktails[index].isLiked.toggle()
        persist()
    }

    func upsertCocktail(_ cocktail: CocktailModel) {
        var updated = cocktail
        updated.syncInstructionsFromStepsIfNeeded()
        if let index = cocktails.firstIndex(where: { $0.id == updated.id }) {
            cocktails[index] = updated
        } else {
            cocktails.insert(updated, at: 0)
        }
        persist()
    }

    func duplicateCocktail(id: UUID) {
        guard let cocktail = cocktail(with: id) else { return }
        upsertCocktail(cocktail.duplicate())
    }

    func recordMadeIt(id: UUID) {
        guard let index = cocktails.firstIndex(where: { $0.id == id }) else { return }
        cocktails[index].madeItCount += 1
        cocktails[index].lastMadeAt = Date()
        persist()
    }

    func cocktail(with id: UUID) -> CocktailModel? {
        cocktails.first { $0.id == id }
    }

    func cocktails(in collection: CocktailCollection) -> [CocktailModel] {
        collection.cocktailIds.compactMap { cocktail(with: $0) }
    }

    // MARK: - Collections

    func upsertCollection(_ collection: CocktailCollection) {
        if let index = collections.firstIndex(where: { $0.id == collection.id }) {
            collections[index] = collection
        } else {
            collections.insert(collection, at: 0)
        }
        persistCollections()
    }

    func deleteCollection(id: UUID) {
        collections.removeAll { $0.id == id }
        if collectionFilterId == id { collectionFilterId = nil }
        persistCollections()
    }

    func toggleCocktailInCollection(cocktailId: UUID, collectionId: UUID) {
        guard let index = collections.firstIndex(where: { $0.id == collectionId }) else { return }
        if collections[index].cocktailIds.contains(cocktailId) {
            collections[index].cocktailIds.removeAll { $0 == cocktailId }
        } else {
            collections[index].cocktailIds.append(cocktailId)
        }
        persistCollections()
    }

    func collection(with id: UUID) -> CocktailCollection? {
        collections.first { $0.id == id }
    }

    // MARK: - Pantry

    func togglePantryIngredient(_ ingredient: String) {
        let key = ingredient.lowercased()
        if pantryIngredients.contains(key) {
            pantryIngredients.remove(key)
        } else {
            pantryIngredients.insert(key)
        }
        savePantry()
    }

    func addCustomPantryIngredient(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces).lowercased()
        guard !trimmed.isEmpty else { return }
        pantryIngredients.insert(trimmed)
        savePantry()
    }

    func clearPantry() {
        pantryIngredients.removeAll()
        savePantry()
    }

    // MARK: - Shopping List

    func toggleShoppingList(cocktailId: UUID) {
        if shoppingListCocktailIds.contains(cocktailId) {
            shoppingListCocktailIds.remove(cocktailId)
        } else {
            shoppingListCocktailIds.insert(cocktailId)
        }
    }

    func clearShoppingList() {
        shoppingListCocktailIds.removeAll()
    }

    // MARK: - Import / Export

    func exportBackupData() -> Data? {
        storageService.exportBackup()
    }

    func importBackupData(_ data: Data) {
        do {
            let backup = try storageService.importBackup(data)
            loadAll()
            importMessage = "Imported \(backup.cocktails.count) cocktails and \(backup.collections.count) collections."
            importIsError = false
        } catch {
            importMessage = error.localizedDescription
            importIsError = true
        }
    }

    func clearImportMessage() {
        importMessage = nil
    }

    // MARK: - Private

    private func matchesFilters(_ cocktail: CocktailModel) -> Bool {
        let matchesFavorite: Bool = {
            switch favoriteFilter {
            case .all: return true
            case .favorites: return cocktail.isLiked
            }
        }()

        let matchesStrength: Bool = {
            guard let strength = strengthFilter.strength else { return true }
            return cocktail.strength == strength
        }()

        let matchesTag: Bool = {
            guard let tagFilter else { return true }
            return cocktail.tags.contains(tagFilter)
        }()

        let matchesCollection: Bool = {
            guard let collectionFilterId,
                  let collection = collection(with: collectionFilterId) else { return true }
            return collection.cocktailIds.contains(cocktail.id)
        }()

        let matchesSearch = cocktail.matchesSearch(searchText)

        return matchesFavorite && matchesStrength && matchesTag
            && matchesCollection && matchesSearch
    }

    private func sort(_ items: [CocktailModel]) -> [CocktailModel] {
        switch sortOption {
        case .dateAdded:
            return items.sorted { $0.createdAt > $1.createdAt }
        case .name:
            return items.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .rating:
            return items.sorted { $0.rating > $1.rating }
        case .strength:
            return items.sorted { $0.strength.sortOrder > $1.strength.sortOrder }
        case .madeItCount:
            return items.sorted { $0.madeItCount > $1.madeItCount }
        }
    }

    private func persist() {
        storageService.saveCocktails(cocktails)
    }

    private func persistCollections() {
        storageService.saveCollections(collections)
    }

    private func removeCocktailsFromCollections(ids: [UUID]) {
        for index in collections.indices {
            collections[index].cocktailIds.removeAll { ids.contains($0) }
        }
        persistCollections()
    }

    private func loadPantry() {
        if let saved = UserDefaults.standard.array(forKey: pantryKey) as? [String] {
            pantryIngredients = Set(saved)
        }
    }

    private func savePantry() {
        UserDefaults.standard.set(Array(pantryIngredients), forKey: pantryKey)
    }
}
