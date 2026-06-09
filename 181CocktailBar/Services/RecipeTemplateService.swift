import Foundation

enum RecipeTemplateService {
    static let templates: [RecipeTemplate] = [
        RecipeTemplate(
            id: "old-fashioned",
            name: "Old Fashioned",
            strength: .strong,
            rating: 5,
            ingredients: """
            2 oz Bourbon
            1 sugar cube
            2 dashes Angostura bitters
            Orange peel
            """,
            instructionSteps: [
                InstructionStep(text: "Muddle sugar cube with bitters and a splash of water", timerSeconds: nil),
                InstructionStep(text: "Add bourbon and ice, stir until chilled", timerSeconds: 30),
                InstructionStep(text: "Express orange peel over glass and garnish", timerSeconds: nil)
            ],
            tags: [.classic]
        ),
        RecipeTemplate(
            id: "margarita",
            name: "Margarita",
            strength: .medium,
            rating: 4,
            ingredients: """
            2 oz Tequila
            1 oz Lime juice
            0.75 oz Triple sec
            Salt for rim
            """,
            instructionSteps: [
                InstructionStep(text: "Rim glass with salt", timerSeconds: nil),
                InstructionStep(text: "Shake all ingredients with ice", timerSeconds: 15),
                InstructionStep(text: "Strain into glass over fresh ice", timerSeconds: nil)
            ],
            tags: [.classic, .party]
        ),
        RecipeTemplate(
            id: "mojito",
            name: "Mojito",
            strength: .light,
            rating: 4,
            ingredients: """
            2 oz White rum
            1 oz Lime juice
            2 tsp Sugar
            6 Mint leaves
            Soda water
            """,
            instructionSteps: [
                InstructionStep(text: "Muddle mint leaves with sugar and lime juice", timerSeconds: nil),
                InstructionStep(text: "Add rum and ice, top with soda water", timerSeconds: nil),
                InstructionStep(text: "Stir gently and garnish with mint sprig", timerSeconds: 10)
            ],
            tags: [.tropical, .party]
        ),
        RecipeTemplate(
            id: "virgin-mojito",
            name: "Virgin Mojito",
            strength: .light,
            rating: 3,
            ingredients: """
            1 oz Lime juice
            2 tsp Sugar
            8 Mint leaves
            Soda water
            """,
            instructionSteps: [
                InstructionStep(text: "Muddle mint with sugar and lime", timerSeconds: nil),
                InstructionStep(text: "Fill glass with ice and top with soda", timerSeconds: nil),
                InstructionStep(text: "Stir and garnish", timerSeconds: 10)
            ],
            tags: [.tropical, .nonAlcoholic]
        ),
        RecipeTemplate(
            id: "piña-colada",
            name: "Piña Colada",
            strength: .medium,
            rating: 4,
            ingredients: """
            2 oz White rum
            3 oz Pineapple juice
            1 oz Coconut cream
            """,
            instructionSteps: [
                InstructionStep(text: "Blend all ingredients with crushed ice", timerSeconds: 20),
                InstructionStep(text: "Pour into hurricane glass", timerSeconds: nil),
                InstructionStep(text: "Garnish with pineapple wedge", timerSeconds: nil)
            ],
            tags: [.tropical, .party]
        )
    ]
}
