import SwiftUI

@main
struct ShiftShieldApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @StateObject private var appState = AppState.shared
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                } else if hasCompletedOnboarding {
                    MainTabView()
                        .transition(.opacity)
                } else {
                    OnboardingView()
                        .transition(.opacity)
                }
            }
            .environmentObject(appState)
            .animation(.easeInOut(duration: 0.5), value: showSplash)
            .animation(.easeInOut(duration: 0.4), value: hasCompletedOnboarding)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation { showSplash = false }
                }
                NotificationManager.shared.requestPermission()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    NotificationManager.shared.scheduleShiftChangeReminder()
                }
                // Wire Watch connectivity
                PhoneConnectivityManager.shared.attach(appState: appState)
            }
        }
    }
}

// MARK: - Splash Screen

struct SplashView: View {
    @State private var scale: CGFloat = 0.7
    @State private var opacity: Double = 0
    @State private var glowOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0

    private let bg1 = Color(red: 0.04, green: 0.09, blue: 0.16)
    private let bg2 = Color(red: 0.05, green: 0.20, blue: 0.26)
    private let teal = Color(red: 0.18, green: 0.83, blue: 0.75)

    var body: some View {
        ZStack {
            LinearGradient(colors: [bg1, bg2], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            Circle()
                .fill(teal.opacity(glowOpacity))
                .frame(width: 320, height: 320)
                .blur(radius: 70)
                .offset(y: -60)

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(teal.opacity(0.12))
                        .frame(width: 110, height: 110)
                    Circle()
                        .stroke(teal.opacity(0.30), lineWidth: 1.5)
                        .frame(width: 110, height: 110)
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 46, weight: .medium))
                        .foregroundStyle(teal)
                }
                .scaleEffect(scale)
                .opacity(opacity)

                VStack(spacing: 6) {
                    Text("ShiftShield")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Crew Wellness & Readiness")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(teal.opacity(0.85))
                        .tracking(0.5)
                }
                .opacity(subtitleOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.70)) {
                scale = 1.0
                opacity = 1.0
            }
            withAnimation(.easeIn(duration: 0.6).delay(0.15)) {
                glowOpacity = 0.20
            }
            withAnimation(.easeIn(duration: 0.45).delay(0.30)) {
                subtitleOpacity = 1.0
            }
        }
    }
}
