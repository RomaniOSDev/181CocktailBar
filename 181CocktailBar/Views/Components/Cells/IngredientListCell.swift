import SwiftUI

struct IngredientListCell: View {
    let text: String
    var index: Int? = nil
    @Binding var isChecked: Bool

    init(text: String, index: Int? = nil, isChecked: Binding<Bool> = .constant(false)) {
        self.text = text
        self.index = index
        self._isChecked = isChecked
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) { isChecked.toggle() }
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .stroke(isChecked ? AppTheme.accent : AppTheme.textSecondary.opacity(0.35), lineWidth: 2)
                        .frame(width: 22, height: 22)
                    if isChecked {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(AppTheme.accent)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(AppTheme.background)
                    }
                }
            }
            .buttonStyle(.plain)

            if let index {
                Text("\(index)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                    .frame(width: 20)
            }

            Text(text)
                .font(.body)
                .foregroundStyle(isChecked ? AppTheme.textSecondary : AppTheme.textPrimary)
                .strikethrough(isChecked, color: AppTheme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .depthInset()
    }
}

struct ShoppingIngredientCell: View {
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bag")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 28, height: 28)
                .background {
                    Circle().fill(AppTheme.accent.opacity(0.12))
                }

            Text(text)
                .font(.body)
                .foregroundStyle(AppTheme.textPrimary)

            Spacer()
        }
        .padding(12)
        .cardStyle(elevation: .flat)
    }
}

struct PantryChipCell: View {
    let title: String
    let isActive: Bool
    let showsRemove: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.caption.weight(.semibold))
                if showsRemove {
                    Image(systemName: "xmark")
                        .font(.system(size: 8, weight: .bold))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .foregroundStyle(isActive ? AppTheme.background : AppTheme.textSecondary)
            .background {
                if isActive {
                    Capsule().fill(AppTheme.accent)
                } else {
                    Capsule()
                        .fill(AppTheme.cardGradient)
                        .overlay { Capsule().strokeBorder(AppTheme.accent.opacity(0.15), lineWidth: 1) }
                }
            }
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
