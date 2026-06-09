import Foundation

protocol CocktailStorageServiceProtocol {
    func loadCocktails() -> [CocktailModel]
    func saveCocktails(_ cocktails: [CocktailModel])
    func loadCollections() -> [CocktailCollection]
    func saveCollections(_ collections: [CocktailCollection])
    func exportBackup() -> Data?
    func importBackup(_ data: Data) throws -> AppBackup
}

final class CocktailStorageService: CocktailStorageServiceProtocol {
    private let cocktailsKey = "saved_cocktails"
    private let collectionsKey = "saved_collections"
    private let userDefaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
    }

    func loadCocktails() -> [CocktailModel] {
        guard let data = userDefaults.data(forKey: cocktailsKey) else { return [] }
        do {
            return try decoder.decode([CocktailModel].self, from: data)
        } catch {
            return []
        }
    }

    func saveCocktails(_ cocktails: [CocktailModel]) {
        guard let data = try? encoder.encode(cocktails) else { return }
        userDefaults.set(data, forKey: cocktailsKey)
    }

    func loadCollections() -> [CocktailCollection] {
        guard let data = userDefaults.data(forKey: collectionsKey) else { return [] }
        do {
            return try decoder.decode([CocktailCollection].self, from: data)
                .sorted { $0.createdAt > $1.createdAt }
        } catch {
            return []
        }
    }

    func saveCollections(_ collections: [CocktailCollection]) {
        guard let data = try? encoder.encode(collections) else { return }
        userDefaults.set(data, forKey: collectionsKey)
    }

    func exportBackup() -> Data? {
        let backup = AppBackup(
            cocktails: loadCocktails(),
            collections: loadCollections()
        )
        return try? encoder.encode(backup)
    }

    func importBackup(_ data: Data) throws -> AppBackup {
        let backup = try decoder.decode(AppBackup.self, from: data)
        guard !backup.cocktails.isEmpty || !backup.collections.isEmpty else {
            throw ImportError.emptyBackup
        }
        saveCocktails(backup.cocktails)
        saveCollections(backup.collections)
        return backup
    }
}
