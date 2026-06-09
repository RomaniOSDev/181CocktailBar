import SwiftUI

struct OnboardingPage: Identifiable {
    let id: Int
    let imageName: String
    let icon: String
    let title: String
    let subtitle: String
    let features: [String]

    static let pages: [OnboardingPage] = [
        OnboardingPage(
            id: 0,
            imageName: "home_hero",
            icon: "wineglass.fill",
            title: "Your Personal Bar",
            subtitle: "A beautiful home for every cocktail recipe you love.",
            features: ["Save unlimited recipes", "Rate and favorite drinks", "Dark elegant interface"]
        ),
        OnboardingPage(
            id: 1,
            imageName: "widget_recipes",
            icon: "plus.circle.fill",
            title: "Build Your Collection",
            subtitle: "Add cocktails manually with photos, tags, and step-by-step instructions.",
            features: ["Custom tags & notes", "Portion calculator", "Recipe templates"]
        ),
        OnboardingPage(
            id: 2,
            imageName: "widget_pantry",
            icon: "basket.fill",
            title: "Mix With What You Have",
            subtitle: "Tell the app what's in your bar and discover what you can make tonight.",
            features: ["Smart pantry matching", "Quick-add ingredients", "Instant recipe suggestions"]
        ),
        OnboardingPage(
            id: 3,
            imageName: "widget_collections",
            icon: "folder.fill",
            title: "Curate Your Menus",
            subtitle: "Group cocktails into collections for parties, dates, or any occasion.",
            features: ["Custom collections", "Shopping lists", "Export & backup"]
        )
    ]
}

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var currentPage = 0

    private var isLastPage: Bool {
        currentPage == OnboardingPage.pages.count - 1
    }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            Rectangle().fill(AppTheme.screenGlow).ignoresSafeArea().allowsHitTesting(false)

            VStack(spacing: 0) {
                topBar

                TabView(selection: $currentPage) {
                    ForEach(OnboardingPage.pages) { page in
                        OnboardingPageView(page: page)
                            .tag(page.id)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                bottomControls
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "wineglass.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("Step \(currentPage + 1) of \(OnboardingPage.pages.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.textSecondary)
            }

            Spacer()

            if !isLastPage {
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.textSecondary)
            }
        }
        .padding(.horizontal, AppLayout.horizontalPadding)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: - Bottom

    private var bottomControls: some View {
        VStack(spacing: 20) {
            OnboardingPageIndicator(count: OnboardingPage.pages.count, current: currentPage)

            Button(action: advance) {
                HStack(spacing: 8) {
                    Text(isLastPage ? "Get Started" : "Continue")
                        .font(.headline.weight(.bold))
                    Image(systemName: isLastPage ? "arrow.right.circle.fill" : "chevron.right")
                        .font(.headline)
                }
                .foregroundStyle(AppTheme.background)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background { Capsule().fill(AppTheme.accent) }
                .clipShape(Capsule())
                .overlay {
                    Capsule()
                        .strokeBorder(AppTheme.accent.opacity(0.4), lineWidth: 1)
                }
                .shadow(color: AppTheme.accent.opacity(0.35), radius: 8, y: 4)
            }
            .padding(.horizontal, AppLayout.horizontalPadding)
        }
        .padding(.bottom, 36)
        .padding(.top, 12)
    }

    private func advance() {
        if isLastPage {
            completeOnboarding()
        } else {
            currentPage += 1
        }
    }

    private func completeOnboarding() {
        OnboardingService.markCompleted()
        onComplete()
    }
}

// MARK: - Page View

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                imageHeader

                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: page.icon)
                            .iconCircle(size: 40, filled: true)
                        Text(page.title)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)
                    }

                    Text(page.subtitle)
                        .font(.body)
                        .foregroundStyle(AppTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(spacing: 10) {
                        ForEach(page.features, id: \.self) { feature in
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.accent)
                                Text(feature)
                                    .font(.subheadline)
                                    .foregroundStyle(AppTheme.textPrimary)
                                Spacer()
                            }
                            .padding(.vertical, 10)
                            .padding(.horizontal, 12)
                            .depthInset(radius: 10)
                        }
                    }
                }
                .padding(18)
                .cardStyle(elevation: .raised)
            }
            .padding(.horizontal, AppLayout.horizontalPadding)
            .padding(.bottom, 8)
        }
    }

    private var imageHeader: some View {
        ZStack(alignment: .bottomLeading) {
            Image(page.imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 220)
                .clipped()

            LinearGradient(
                colors: [.clear, AppTheme.background.opacity(0.55), AppTheme.background.opacity(0.9)],
                startPoint: .top,
                endPoint: .bottom
            )

            HStack(spacing: 6) {
                Image(systemName: page.icon)
                    .font(.caption.weight(.bold))
                Text(page.title)
                    .font(.caption.weight(.bold))
            }
            .foregroundStyle(AppTheme.background)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background { Capsule().fill(AppTheme.accent) }
            .clipShape(Capsule())
            .padding(16)
        }
        .frame(height: 220)
        .heroFrame()
    }
}

// MARK: - Page Indicator

private struct OnboardingPageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(
                        index == current
                            ? AnyShapeStyle(AppTheme.accent)
                            : AnyShapeStyle(AppTheme.textSecondary.opacity(0.25))
                    )
                    .frame(width: index == current ? 28 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.25), value: current)
            }
        }
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
