import Foundation

struct RecipeTemplate: Identifiable {
    let id: String
    let name: String
    let strength: Strength
    let rating: Int
    let ingredients: String
    let instructionSteps: [InstructionStep]
    let tags: [CocktailTag]

    var instructions: String {
        instructionSteps.enumerated()
            .map { "\($0.offset + 1). \($0.element.text)" }
            .joined(separator: "\n")
    }

    func toCocktailModel() -> CocktailModel {
        CocktailModel(
            name: name,
            strength: strength,
            rating: rating,
            ingredients: ingredients,
            instructions: instructions,
            tags: tags,
            instructionSteps: instructionSteps
        )
    }
}
