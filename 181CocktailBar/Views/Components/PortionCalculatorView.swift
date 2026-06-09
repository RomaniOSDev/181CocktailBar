import SwiftUI

struct PortionCalculatorView: View {
    let ingredients: [String]

    @State private var multiplier: Double = 1

    private let presets: [(label: String, value: Double)] = [
        ("×1", 1), ("×2", 2), ("×3", 3), ("×4", 4)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                ForEach(presets, id: \.label) { preset in
                    Button(preset.label) {
                        withAnimation(.easeInOut(duration: 0.2)) { multiplier = preset.value }
                    }
                    .font(.caption.weight(.bold))
                    .foregroundStyle(multiplier == preset.value ? AppTheme.background : AppTheme.accent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background {
                        if multiplier == preset.value {
                            Capsule().fill(AppTheme.accent)
                        } else {
                            Capsule().fill(AppTheme.accent.opacity(0.1))
                        }
                    }
                    .clipShape(Capsule())
                }
            }

            Stepper("Custom: ×\(formatMultiplier(multiplier))", value: $multiplier, in: 1...10, step: 0.5)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.textSecondary)

            VStack(spacing: 6) {
                ForEach(Array(scaledIngredients.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppTheme.accent)
                            .frame(width: 18)
                        Text(item)
                            .font(.body)
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 10)
                    .depthInset(radius: 8)
                }
            }
        }
    }

    private var scaledIngredients: [String] {
        IngredientScaler.scaledIngredients(ingredients, multiplier: multiplier)
    }

    private func formatMultiplier(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 { return String(Int(value)) }
        return String(format: "%.1f", value)
    }
}
