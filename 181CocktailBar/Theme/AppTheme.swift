import SwiftUI
import UIKit

// MARK: - Palette (#02102b, #0a1a3b, #ffbe00, #bd0e1b, #3cc45b)
// Identical in light and dark mode — no adaptive overrides.

enum CardElevation: Equatable {
    case flat
    case raised
    case prominent

    var shadowRadius: CGFloat {
        switch self {
        case .flat: return 0
        case .raised: return 5
        case .prominent: return 9
        }
    }

    var shadowY: CGFloat {
        switch self {
        case .flat: return 0
        case .raised: return 3
        case .prominent: return 5
        }
    }

    var shadowOpacity: Double {
        switch self {
        case .flat: return 0
        case .raised: return 0.35
        case .prominent: return 0.45
        }
    }
}

enum AppTheme {
    static let background = Color(hex: "02102b")
    static let card = Color(hex: "0a1a3b")
    static let accent = Color(hex: "ffbe00")
    static let danger = Color(hex: "bd0e1b")
    static let strengthLight = Color(hex: "3cc45b")
    static let textPrimary = Color("TextPrimary")
    static let textSecondary = Color("TextSecondary")

    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [card, background],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var cardBorder: Color {
        accent.opacity(0.25)
    }

    static var heroGradient: LinearGradient {
        LinearGradient(
            colors: [card, background],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var screenGlow: RadialGradient {
        RadialGradient(
            colors: [accent.opacity(0.06), Color.clear],
            center: .topLeading,
            startRadius: 0,
            endRadius: 320
        )
    }

    static func strengthColor(_ strength: Strength) -> Color {
        switch strength {
        case .light: return strengthLight
        case .medium: return accent
        case .strong: return danger
        }
    }

    static func configureAppearance() {
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(background)
        tabAppearance.stackedLayoutAppearance.normal.iconColor = UIColor(textSecondary)
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(textSecondary)
        ]
        tabAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(accent)
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(accent)
        ]
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(background)
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor(textPrimary)]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(textPrimary)]
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }
}

enum AppLayout {
    static let cardRadius: CGFloat = 16
    static let thumbSize: CGFloat = 72
    static let horizontalPadding: CGFloat = 16
    static let cellSpacing: CGFloat = 12
}

struct DepthSurface: View {
    var radius: CGFloat = AppLayout.cardRadius
    var accentEdge: Bool = false
    var strength: Strength? = nil

    var body: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(AppTheme.cardGradient)

            if accentEdge, let strength {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(AppTheme.strengthColor(strength))
                    .frame(width: 4)
                    .padding(.vertical, 10)
            }
        }
        .overlay {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(AppTheme.cardBorder, lineWidth: 1)
        }
    }
}

struct AppBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            Rectangle()
                .fill(AppTheme.screenGlow)
                .ignoresSafeArea()
                .allowsHitTesting(false)
            content
        }
    }
}

struct CardStyle: ViewModifier {
    var accentEdge: Bool = false
    var strength: Strength? = nil
    var elevation: CardElevation = .flat
    var radius: CGFloat = AppLayout.cardRadius

    func body(content: Content) -> some View {
        content
            .background {
                DepthSurface(radius: radius, accentEdge: accentEdge, strength: strength)
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .modifier(ConditionalShadow(elevation: elevation))
    }
}

private struct ConditionalShadow: ViewModifier {
    let elevation: CardElevation

    func body(content: Content) -> some View {
        if elevation == .flat {
            content
        } else {
            content.shadow(
                color: AppTheme.background.opacity(elevation.shadowOpacity),
                radius: elevation.shadowRadius,
                y: elevation.shadowY
            )
        }
    }
}

struct IconCircleStyle: ViewModifier {
    var size: CGFloat = 44
    var filled: Bool = false

    func body(content: Content) -> some View {
        content
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(filled ? AppTheme.background : AppTheme.accent)
            .frame(width: size, height: size)
            .background {
                Circle().fill(filled ? AppTheme.accent : AppTheme.card)
            }
            .overlay {
                Circle()
                    .strokeBorder(AppTheme.accent.opacity(filled ? 0.5 : 0.3), lineWidth: 1)
            }
    }
}

struct DepthInsetStyle: ViewModifier {
    var radius: CGFloat = 10

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(AppTheme.background)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(AppTheme.accent.opacity(0.15), lineWidth: 1)
                    }
            }
    }
}

struct HeroFrameStyle: ViewModifier {
    var radius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(AppTheme.cardBorder, lineWidth: 1)
            }
            .shadow(color: AppTheme.background.opacity(0.45), radius: 9, y: 5)
    }
}

struct AccentButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(AppTheme.background)
            .background { Capsule().fill(AppTheme.accent) }
            .clipShape(Capsule())
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 0; g = 0; b = 0
        }
        self.init(red: r, green: g, blue: b)
    }
}

extension View {
    func appBackground() -> some View {
        modifier(AppBackgroundModifier())
    }

    func cardStyle(
        accentEdge: Bool = false,
        strength: Strength? = nil,
        elevation: CardElevation = .flat,
        radius: CGFloat = AppLayout.cardRadius
    ) -> some View {
        modifier(CardStyle(
            accentEdge: accentEdge,
            strength: strength,
            elevation: elevation,
            radius: radius
        ))
    }

    func iconCircle(size: CGFloat = 44, filled: Bool = false) -> some View {
        modifier(IconCircleStyle(size: size, filled: filled))
    }

    func depthInset(radius: CGFloat = 10) -> some View {
        modifier(DepthInsetStyle(radius: radius))
    }

    func heroFrame(radius: CGFloat = 20) -> some View {
        modifier(HeroFrameStyle(radius: radius))
    }

    func accentButton() -> some View {
        modifier(AccentButtonStyle())
    }
}
