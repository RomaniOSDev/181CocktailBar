import SwiftUI

struct StrengthIndicatorView: View {
    let strength: Strength
    var showLabel: Bool = false
    var iconSize: CGFloat = 14

    private var iconColor: Color {
        switch strength {
        case .light: return AppTheme.strengthLight
        case .medium: return AppTheme.accent
        case .strong: return AppTheme.danger
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            HStack(spacing: 2) {
                ForEach(0..<strength.iconCount, id: \.self) { _ in
                    Image(systemName: "wineglass.fill")
                        .font(.system(size: iconSize))
                        .foregroundStyle(iconColor)
                }
            }

            if showLabel {
                Text(strength.displayName)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}
