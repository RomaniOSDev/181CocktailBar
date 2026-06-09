import Foundation

enum Strength: String, Codable, CaseIterable, Identifiable {
    case light
    case medium
    case strong

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .light: return "Light"
        case .medium: return "Medium"
        case .strong: return "Strong"
        }
    }

    var iconCount: Int {
        switch self {
        case .light: return 1
        case .medium: return 2
        case .strong: return 3
        }
    }

    var sortOrder: Int {
        switch self {
        case .light: return 0
        case .medium: return 1
        case .strong: return 2
        }
    }
}

struct CocktailModel: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var strength: Strength
    var rating: Int
    var ingredients: String
    var instructions: String
    var isLiked: Bool
    var imageData: Data?
    var createdAt: Date
    var tags: [CocktailTag]
    var notes: String
    var madeItCount: Int
    var lastMadeAt: Date?
    var instructionSteps: [InstructionStep]

    enum CodingKeys: String, CodingKey {
        case id, name, strength, rating, ingredients, instructions
        case isLiked, imageData, createdAt, tags, notes
        case madeItCount, lastMadeAt, instructionSteps
    }

    init(
        id: UUID = UUID(),
        name: String,
        strength: Strength,
        rating: Int,
        ingredients: String,
        instructions: String,
        isLiked: Bool = false,
        imageData: Data? = nil,
        createdAt: Date = Date(),
        tags: [CocktailTag] = [],
        notes: String = "",
        madeItCount: Int = 0,
        lastMadeAt: Date? = nil,
        instructionSteps: [InstructionStep] = []
    ) {
        self.id = id
        self.name = name
        self.strength = strength
        self.rating = min(max(rating, 1), 5)
        self.ingredients = ingredients
        self.instructions = instructions
        self.isLiked = isLiked
        self.imageData = imageData
        self.createdAt = createdAt
        self.tags = tags
        self.notes = notes
        self.madeItCount = madeItCount
        self.lastMadeAt = lastMadeAt
        self.instructionSteps = instructionSteps
        syncInstructionsFromStepsIfNeeded()
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        strength = try container.decode(Strength.self, forKey: .strength)
        rating = try container.decode(Int.self, forKey: .rating)
        ingredients = try container.decode(String.self, forKey: .ingredients)
        instructions = try container.decode(String.self, forKey: .instructions)
        isLiked = try container.decodeIfPresent(Bool.self, forKey: .isLiked) ?? false
        imageData = try container.decodeIfPresent(Data.self, forKey: .imageData)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        tags = try container.decodeIfPresent([CocktailTag].self, forKey: .tags) ?? []
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        madeItCount = try container.decodeIfPresent(Int.self, forKey: .madeItCount) ?? 0
        lastMadeAt = try container.decodeIfPresent(Date.self, forKey: .lastMadeAt)
        instructionSteps = try container.decodeIfPresent([InstructionStep].self, forKey: .instructionSteps) ?? []
        migrateLegacyInstructionsIfNeeded()
    }

    var ingredientsList: [String] {
        ingredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    var resolvedSteps: [InstructionStep] {
        if instructionSteps.isEmpty {
            return instructions
                .components(separatedBy: .newlines)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .map { InstructionStep(text: $0) }
        }
        return instructionSteps
    }

    var shareText: String {
        var text = "\(name)\n"
        text += "Strength: \(strength.displayName)\n"
        text += "Rating: \(rating)/5\n"
        if !tags.isEmpty {
            text += "Tags: \(tags.map(\.displayName).joined(separator: ", "))\n"
        }
        text += "\nIngredients:\n"
        for ingredient in ingredientsList {
            text += "• \(ingredient)\n"
        }
        text += "\nInstructions:\n"
        for (index, step) in resolvedSteps.enumerated() {
            var line = "\(index + 1). \(step.text)"
            if let timer = step.timerLabel {
                line += " (\(timer))"
            }
            text += line + "\n"
        }
        if !notes.isEmpty {
            text += "\nNotes:\n\(notes)"
        }
        return text
    }

    func duplicate() -> CocktailModel {
        CocktailModel(
            name: "\(name) Copy",
            strength: strength,
            rating: rating,
            ingredients: ingredients,
            instructions: instructions,
            isLiked: false,
            imageData: imageData,
            tags: tags,
            notes: notes,
            instructionSteps: instructionSteps
        )
    }

    func matchesSearch(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return true }
        if name.lowercased().contains(q) { return true }
        if ingredients.lowercased().contains(q) { return true }
        if notes.lowercased().contains(q) { return true }
        return tags.contains { $0.displayName.lowercased().contains(q) }
    }

    func matchesPantry(_ available: Set<String>) -> Bool {
        guard !available.isEmpty else { return false }
        return ingredientsList.allSatisfy { ingredient in
            available.contains { item in
                ingredient.localizedCaseInsensitiveContains(item)
                    || item.localizedCaseInsensitiveContains(ingredient)
            }
        }
    }

    mutating func syncInstructionsFromStepsIfNeeded() {
        guard !instructionSteps.isEmpty else { return }
        instructions = instructionSteps.enumerated()
            .map { "\($0.offset + 1). \($0.element.text)" }
            .joined(separator: "\n")
    }

    private mutating func migrateLegacyInstructionsIfNeeded() {
        guard instructionSteps.isEmpty, !instructions.isEmpty else { return }
        instructionSteps = instructions
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .map { line in
                let cleaned = line.replacingOccurrences(
                    of: "^\\d+\\.\\s*",
                    with: "",
                    options: .regularExpression
                )
                return InstructionStep(text: cleaned)
            }
    }
}
