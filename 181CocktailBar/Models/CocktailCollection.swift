import Foundation

struct CocktailCollection: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var cocktailIds: [UUID]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        cocktailIds: [UUID] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.cocktailIds = cocktailIds
        self.createdAt = createdAt
    }
}
