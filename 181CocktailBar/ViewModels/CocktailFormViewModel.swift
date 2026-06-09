import Combine
import Foundation
import PhotosUI
import SwiftUI

@MainActor
final class CocktailFormViewModel: ObservableObject {
    @Published var name: String = ""
    @Published var strength: Strength = .medium
    @Published var rating: Int = 3
    @Published var ingredients: String = ""
    @Published var instructions: String = ""
    @Published var instructionSteps: [InstructionStep] = [InstructionStep(text: "")]
    @Published var tags: Set<CocktailTag> = []
    @Published var notes: String = ""
    @Published var isLiked: Bool = false
    @Published var selectedPhotoItem: PhotosPickerItem?
    @Published var imageData: Data?
    @Published var validationMessage: String?

    private let existingCocktail: CocktailModel?

    var isEditing: Bool { existingCocktail != nil }

    var navigationTitle: String {
        isEditing ? "Edit Cocktail" : "New Cocktail"
    }

    init(cocktail: CocktailModel? = nil, template: RecipeTemplate? = nil) {
        self.existingCocktail = cocktail
        if let cocktail {
            name = cocktail.name
            strength = cocktail.strength
            rating = cocktail.rating
            ingredients = cocktail.ingredients
            instructions = cocktail.instructions
            instructionSteps = cocktail.resolvedSteps
            tags = Set(cocktail.tags)
            notes = cocktail.notes
            isLiked = cocktail.isLiked
            imageData = cocktail.imageData
        } else if let template {
            name = template.name
            strength = template.strength
            rating = template.rating
            ingredients = template.ingredients
            instructions = template.instructions
            instructionSteps = template.instructionSteps
            tags = Set(template.tags)
        }
    }

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !ingredients.trimmingCharacters(in: .whitespaces).isEmpty
            && !validSteps.isEmpty
    }

    var validSteps: [InstructionStep] {
        instructionSteps
            .map { InstructionStep(id: $0.id, text: $0.text.trimmingCharacters(in: .whitespaces), timerSeconds: $0.timerSeconds) }
            .filter { !$0.text.isEmpty }
    }

    func addStep() {
        instructionSteps.append(InstructionStep(text: ""))
    }

    func removeStep(at offsets: IndexSet) {
        instructionSteps.remove(atOffsets: offsets)
        if instructionSteps.isEmpty {
            instructionSteps = [InstructionStep(text: "")]
        }
    }

    func loadSelectedPhoto() async {
        guard let selectedPhotoItem else { return }
        if let data = try? await selectedPhotoItem.loadTransferable(type: Data.self) {
            imageData = data
        }
    }

    func buildCocktail() -> CocktailModel? {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        let trimmedIngredients = ingredients.trimmingCharacters(in: .whitespaces)
        let steps = validSteps

        guard !trimmedName.isEmpty else {
            validationMessage = "Name is required."
            return nil
        }
        guard !trimmedIngredients.isEmpty else {
            validationMessage = "Ingredients are required."
            return nil
        }
        guard !steps.isEmpty else {
            validationMessage = "At least one instruction step is required."
            return nil
        }

        validationMessage = nil
        let instructionsText = steps.enumerated()
            .map { "\($0.offset + 1). \($0.element.text)" }
            .joined(separator: "\n")

        if let existingCocktail {
            return CocktailModel(
                id: existingCocktail.id,
                name: trimmedName,
                strength: strength,
                rating: rating,
                ingredients: trimmedIngredients,
                instructions: instructionsText,
                isLiked: isLiked,
                imageData: imageData,
                createdAt: existingCocktail.createdAt,
                tags: Array(tags),
                notes: notes.trimmingCharacters(in: .whitespaces),
                madeItCount: existingCocktail.madeItCount,
                lastMadeAt: existingCocktail.lastMadeAt,
                instructionSteps: steps
            )
        }

        return CocktailModel(
            name: trimmedName,
            strength: strength,
            rating: rating,
            ingredients: trimmedIngredients,
            instructions: instructionsText,
            isLiked: isLiked,
            imageData: imageData,
            tags: Array(tags),
            notes: notes.trimmingCharacters(in: .whitespaces),
            instructionSteps: steps
        )
    }
}
