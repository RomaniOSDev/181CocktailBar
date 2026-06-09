import Foundation

enum CocktailTag: String, Codable, CaseIterable, Identifiable {
    case classic
    case tropical
    case nonAlcoholic
    case party

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .classic: return "Classic"
        case .tropical: return "Tropical"
        case .nonAlcoholic: return "Non-Alcoholic"
        case .party: return "Party"
        }
    }

    var iconName: String {
        switch self {
        case .classic: return "star.circle"
        case .tropical: return "sun.max"
        case .nonAlcoholic: return "leaf"
        case .party: return "party.popper"
        }
    }
}
