import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0

    private let pages: [(icon: String, title: String, body: String)] = [
        ("shield.checkered", "ShiftShield", "Readiness, training, communication, and wellness — all in one platform built for first responders."),
        ("leaf.fill", "MindShield", "Stigma‑free, private wellness check‑ins. Your answers are never shown to leadership — only anonymous trends."),
        ("lock.shield.fill", "Privacy First", "Individual responses stay yours. Leadership only sees aggregated, anonymous wellness trends to support the crew."),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { i in
                    pageView(pages[i]).tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            bottomButton
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
    }

    private func pageView(_ page: (icon: String, title: String, body: String)) -> some View {
        VStack(spacing: 20) {
            Spacer()
            iconCircle(page.icon)
            Text(page.title)
                .font(.title).fontWeight(.bold)
            Text(page.body)
                .font(.body)
                .foregroundStyle(AppColors.subtleText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
            Spacer()
        }
    }

    private func iconCircle(_ name: String) -> some View {
        ZStack {
            Circle()
                .fill(AppColors.heroGradient)
                .frame(width: 100, height: 100)
            Image(systemName: name)
                .font(.system(size: 40))
                .foregroundStyle(.white)
        }
    }

    private var bottomButton: some View {
        let isLast = currentPage == pages.count - 1
        return Button {
            if isLast {
                hasCompletedOnboarding = true
            } else {
                withAnimation { currentPage += 1 }
            }
        } label: {
            Text(isLast ? "Get Started" : "Continue")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(AppColors.accent)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }
}
