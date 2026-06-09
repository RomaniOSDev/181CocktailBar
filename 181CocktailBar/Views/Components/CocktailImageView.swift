import SwiftUI

struct CocktailImageView: View {
    let imageData: Data?
    var strength: Strength = .medium
    var height: CGFloat = 260

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Group {
                if let imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        AppTheme.heroGradient
                        Image(systemName: "wineglass.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(AppTheme.accent.opacity(0.35))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height)

            LinearGradient(
                colors: [.clear, AppTheme.background.opacity(0.75)],
                startPoint: .center,
                endPoint: .bottom
            )
            .frame(height: height * 0.55)
        }
        .frame(height: height)
        .heroFrame(radius: 20)
    }
}
