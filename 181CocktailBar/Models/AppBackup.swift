import Foundation

struct AppBackup: Codable {
    var cocktails: [CocktailModel]
    var collections: [CocktailCollection]
    var exportedAt: Date

    init(cocktails: [CocktailModel], collections: [CocktailCollection], exportedAt: Date = Date()) {
        self.cocktails = cocktails
        self.collections = collections
        self.exportedAt = exportedAt
    }
}

enum ImportError: LocalizedError {
    case invalidFormat
    case emptyBackup

    var errorDescription: String? {
        switch self {
        case .invalidFormat: return "Invalid backup file format."
        case .emptyBackup: return "Backup file contains no data."
        }
    }
}
