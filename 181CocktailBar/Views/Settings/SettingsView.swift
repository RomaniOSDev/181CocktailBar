import StoreKit
import SwiftUI

struct SettingsView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                VStack(spacing: 0) {
                    SettingsRow(
                        title: "Rate Us",
                        subtitle: "Enjoying the app? Leave a review",
                        icon: "star.fill"
                    ) {
                        rateApp()
                    }

                    settingsDivider

                    SettingsRow(
                        title: "Privacy Policy",
                        subtitle: "How we handle your data",
                        icon: "hand.raised.fill"
                    ) {
                        openPolicy(urlString: "https://www.termsfeed.com/live/a2dac88f-94ac-4e8d-9169-e6087fe686a5")
                    }

                    settingsDivider

                    SettingsRow(
                        title: "Terms of Service",
                        subtitle: "Terms and conditions of use",
                        icon: "doc.text.fill"
                    ) {
                        openPolicy(urlString: "https://www.termsfeed.com/live/edfc04c9-1bd5-4251-bff0-442203e3c897")
                    }
                }
                .cardStyle(elevation: .raised)
            }
            .padding(AppLayout.horizontalPadding)
            .padding(.bottom, 24)
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .appBackground()
    }

    private var settingsDivider: some View {
        Rectangle()
            .fill(AppTheme.accent.opacity(0.1))
            .frame(height: 1)
            .padding(.leading, 62)
    }

    private func openPolicy(urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

private struct SettingsRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .iconCircle(size: 42)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(AppTheme.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.textSecondary.opacity(0.45))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
