import SwiftUI

struct CocktailThumbnailView: View {
    let imageData: Data?
    let strength: Strength
    var size: CGFloat = AppLayout.thumbSize

    private var radius: CGFloat { size * 0.19 }

    var body: some View {
        ZStack {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [
                        AppTheme.strengthColor(strength).opacity(0.4),
                        AppTheme.card
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "wineglass.fill")
                    .font(.system(size: size * 0.35))
                    .foregroundStyle(AppTheme.accent.opacity(0.6))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(AppTheme.cardBorder, lineWidth: 1)
        }
    }
}
