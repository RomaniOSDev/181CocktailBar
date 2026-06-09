import Foundation

enum IngredientScaler {
    static func scaledIngredients(_ ingredients: [String], multiplier: Double) -> [String] {
        ingredients.map { scaleLine($0, multiplier: multiplier) }
    }

    private static func scaleLine(_ line: String, multiplier: Double) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard multiplier != 1 else { return trimmed }

        let pattern = #"^(\d+(?:\.\d+)?|\d+/\d+)\s*(.*)$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
              let qtyRange = Range(match.range(at: 1), in: trimmed),
              let restRange = Range(match.range(at: 2), in: trimmed) else {
            return trimmed
        }

        let qtyString = String(trimmed[qtyRange])
        let rest = String(trimmed[restRange])
        guard let scaled = scaleQuantity(qtyString, by: multiplier) else { return trimmed }
        return "\(scaled) \(rest)".trimmingCharacters(in: .whitespaces)
    }

    private static func scaleQuantity(_ value: String, by multiplier: Double) -> String? {
        if value.contains("/") {
            let parts = value.split(separator: "/")
            guard parts.count == 2,
                  let numerator = Double(parts[0]),
                  let denominator = Double(parts[1]),
                  denominator != 0 else { return nil }
            let result = (numerator / denominator) * multiplier
            return formatNumber(result)
        }
        guard let number = Double(value) else { return nil }
        return formatNumber(number * multiplier)
    }

    private static func formatNumber(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        return String(format: "%.1f", value)
    }
}
