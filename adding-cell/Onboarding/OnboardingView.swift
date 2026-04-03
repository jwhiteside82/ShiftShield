import SwiftUI

// MARK: - Data

private struct OnboardingPage {
    let icon: String
    let accentColor: Color
    let gradientColors: [Color]
    let badge: String
    let title: String
    let subtitle: String
    let bullets: [String]
}

private let pages: [OnboardingPage] = [
    OnboardingPage(
        icon: "shield.checkered",
        accentColor: Color(red: 0.18, green: 0.83, blue: 0.75),
        gradientColors: [Color(red: 0.04, green: 0.09, blue: 0.16), Color(red: 0.05, green: 0.25, blue: 0.30)],
        badge: "WELCOME TO",
        title: "ShiftShield",
        subtitle: "The only platform built from the ground up for first responder readiness, wellness, and team communication.",
        bullets: ["Real-time readiness tracking", "Micro-training drills on shift", "Seamless shift handoff notes"]
    ),
    OnboardingPage(
        icon: "leaf.fill",
        accentColor: Color(red: 0.34, green: 0.90, blue: 0.60),
        gradientColors: [Color(red: 0.04, green: 0.14, blue: 0.10), Color(red: 0.05, green: 0.28, blue: 0.20)],
        badge: "INTRODUCING",
        title: "MindShield",
        subtitle: "Stigma-free crew wellness. Private check-ins track your mental bandwidth — never shown to leadership.",
        bullets: ["Non-clinical daily check-ins", "Trend-based personal insights", "Anonymous aggregates for leadership"]
    ),
    OnboardingPage(
        icon: "lock.shield.fill",
        accentColor: Color(red: 0.60, green: 0.60, blue: 1.00),
        gradientColors: [Color(red: 0.07, green: 0.07, blue: 0.20), Color(red: 0.10, green: 0.08, blue: 0.30)],
        badge: "BUILT ON",
        title: "Privacy First",
        subtitle: "Your responses are always yours. Leadership only sees aggregated, anonymous crew wellness trends.",
        bullets: ["Zero individual data to leadership", "Encrypted local storage", "HIPAA-aligned design principles"]
    ),
    OnboardingPage(
        icon: "building.2.fill",
        accentColor: Color(red: 1.00, green: 0.75, blue: 0.30),
        gradientColors: [Color(red: 0.15, green: 0.10, blue: 0.03), Color(red: 0.25, green: 0.18, blue: 0.04)],
        badge: "READY TO",
        title: "Protect Your Crew",
        subtitle: "Join agencies across the country using ShiftShield to support the people who protect everyone else.",
        bullets: ["Agency-wide deployment ready", "Captain & Chief dashboards", "Peer support & EAP integration"]
    )
]

// MARK: - Main View

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("onboardingRole") private var onboardingRole = ""
    @State private var currentPage = 0
    @State private var showRoleSelection = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            if showRoleSelection {
                RoleSelectionView(onComplete: { role in
                    onboardingRole = role
                    withAnimation(.spring(response: 0.5)) {
                        hasCompletedOnboarding = true
                    }
                })
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            } else {
                pageCarousel
                    .transition(.asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .trailing).combined(with: .opacity)
                    ))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: showRoleSelection)
    }

    // MARK: Carousel

    private var pageCarousel: some View {
        let page = pages[currentPage]
        return ZStack(alignment: .bottom) {
            // Animated gradient background
            LinearGradient(colors: page.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.55), value: currentPage)

            // Floating orb glow
            Circle()
                .fill(page.accentColor.opacity(0.18))
                .frame(width: 340, height: 340)
                .blur(radius: 60)
                .offset(x: 60, y: -180)
                .animation(.easeInOut(duration: 0.55), value: currentPage)

            VStack(spacing: 0) {
                Spacer()
                heroSection(page: page)
                Spacer()
                dotsRow
                    .padding(.bottom, 24)
                bottomButton(page: page)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .gesture(
            DragGesture()
                .onEnded { val in
                    if val.translation.width < -50 && currentPage < pages.count - 1 {
                        withAnimation(.spring(response: 0.4)) { currentPage += 1 }
                    } else if val.translation.width > 50 && currentPage > 0 {
                        withAnimation(.spring(response: 0.4)) { currentPage -= 1 }
                    }
                }
        )
    }

    // MARK: Hero Section

    private func heroSection(page: OnboardingPage) -> some View {
        VStack(spacing: 28) {
            // Badge pill
            Text(page.badge)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2.5)
                .foregroundStyle(page.accentColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(page.accentColor.opacity(0.15), in: Capsule())
                .overlay(Capsule().stroke(page.accentColor.opacity(0.35), lineWidth: 1))

            // Icon with glow ring
            ZStack {
                Circle()
                    .fill(page.accentColor.opacity(0.12))
                    .frame(width: 130, height: 130)
                Circle()
                    .stroke(page.accentColor.opacity(0.30), lineWidth: 1.5)
                    .frame(width: 130, height: 130)
                Image(systemName: page.icon)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundStyle(page.accentColor)
                    .symbolEffect(.pulse, options: .repeating)
            }

            // Text block
            VStack(spacing: 10) {
                Text(page.title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(page.subtitle)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.white.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }

            // Bullet points
            VStack(alignment: .leading, spacing: 10) {
                ForEach(page.bullets, id: \.self) { bullet in
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(page.accentColor)
                            .font(.system(size: 16))
                        Text(bullet)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
            }
            .padding(.horizontal, 40)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .id(currentPage) // Force re-render for transition feel
        .transition(.asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        ))
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: currentPage)
    }

    // MARK: Dots

    private var dotsRow: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { i in
                Capsule()
                    .fill(i == currentPage ? pages[currentPage].accentColor : .white.opacity(0.25))
                    .frame(width: i == currentPage ? 22 : 7, height: 7)
                    .animation(.spring(response: 0.35), value: currentPage)
            }
        }
    }

    // MARK: Button

    private func bottomButton(page: OnboardingPage) -> some View {
        let isLast = currentPage == pages.count - 1
        return Button {
            if isLast {
                withAnimation { showRoleSelection = true }
            } else {
                withAnimation(.spring(response: 0.4)) { currentPage += 1 }
            }
        } label: {
            HStack(spacing: 8) {
                Text(isLast ? "Choose Your Role" : "Continue")
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: isLast ? "person.badge.shield.checkmark.fill" : "arrow.right")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(isLast ? Color(red: 0.04, green: 0.09, blue: 0.16) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(isLast ? page.accentColor : page.accentColor.opacity(0.22))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(page.accentColor.opacity(isLast ? 0 : 0.55), lineWidth: 1.5)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .animation(.spring(response: 0.35), value: currentPage)
    }
}

// MARK: - Role Selection

private struct RoleSelectionView: View {
    let onComplete: (String) -> Void
    @State private var selectedRole: String = ""

    private let roles: [(icon: String, title: String, subtitle: String)] = [
        ("cross.case.fill", "EMT / Paramedic", "Daily readiness, training & wellness"),
        ("star.fill", "Captain / Lieutenant", "Crew oversight & anonymous trends"),
        ("building.columns.fill", "Chief / Admin", "Agency-wide analytics & deployment"),
        ("person.2.fill", "Peer Support", "Crew support & resource routing")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.09, blue: 0.16), Color(red: 0.05, green: 0.18, blue: 0.25)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.18, green: 0.83, blue: 0.75).opacity(0.12))
                .frame(width: 300, height: 300)
                .blur(radius: 50)
                .offset(x: -80, y: -200)

            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    Text("YOUR ROLE")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .tracking(2.5)
                        .foregroundStyle(Color(red: 0.18, green: 0.83, blue: 0.75))
                        .padding(.top, 64)
                    Text("I am a...")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("This helps us personalize your\nShiftShield experience.")
                        .font(.system(size: 15))
                        .foregroundStyle(.white.opacity(0.60))
                        .multilineTextAlignment(.center)
                }
                .padding(.bottom, 36)

                VStack(spacing: 12) {
                    ForEach(roles, id: \.title) { role in
                        RoleCard(role: role, isSelected: selectedRole == role.title) {
                            withAnimation(.spring(response: 0.3)) { selectedRole = role.title }
                        }
                    }
                }
                .padding(.horizontal, 24)

                Spacer()

                Button {
                    onComplete(selectedRole.isEmpty ? "EMT / Paramedic" : selectedRole)
                } label: {
                    HStack(spacing: 8) {
                        Text("Enter ShiftShield")
                            .font(.system(size: 17, weight: .semibold))
                        Image(systemName: "chevron.right.2")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundStyle(Color(red: 0.04, green: 0.09, blue: 0.16))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 17)
                    .background(Color(red: 0.18, green: 0.83, blue: 0.75))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 44)
                .opacity(selectedRole.isEmpty ? 0.55 : 1.0)
                .animation(.spring(response: 0.3), value: selectedRole)
            }
        }
    }
}

private struct RoleCard: View {
    let role: (icon: String, title: String, subtitle: String)
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(accentTeal.opacity(isSelected ? 0.25 : 0.10))
                        .frame(width: 44, height: 44)
                    Image(systemName: role.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(accentTeal)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(role.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(role.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? accentTeal : .white.opacity(0.25))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? accentTeal.opacity(0.12) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isSelected ? accentTeal.opacity(0.55) : Color.white.opacity(0.10), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private let accentTeal = Color(red: 0.18, green: 0.83, blue: 0.75)
}
