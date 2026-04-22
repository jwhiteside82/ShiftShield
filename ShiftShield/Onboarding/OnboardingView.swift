import SwiftUI

// MARK: - Onboarding Page Model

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

// MARK: - Agency Type Model

struct AgencyOption: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color
    let roles: [String]
}

let agencyOptions: [AgencyOption] = [
    AgencyOption(
        icon: "cross.case.fill",
        title: "EMS",
        subtitle: "Emergency Medical Services",
        accentColor: Color(red: 0.18, green: 0.83, blue: 0.75),
        roles: ["EMT / AEMT / Paramedic", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "flame.fill",
        title: "Fire",
        subtitle: "Fire Department",
        accentColor: Color(red: 1.00, green: 0.45, blue: 0.20),
        roles: ["Fire Fighter", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "staroflife.fill",
        title: "Fire / EMS",
        subtitle: "Combined Fire & EMS Agency",
        accentColor: Color(red: 0.95, green: 0.65, blue: 0.15),
        roles: ["EMT / AEMT / Paramedic", "Fire Fighter", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "shield.fill",
        title: "Law Enforcement",
        subtitle: "Police / Sheriff / Patrol",
        accentColor: Color(red: 0.40, green: 0.55, blue: 1.00),
        roles: ["Police Officer", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "antenna.radiowaves.left.and.right",
        title: "Dispatch",
        subtitle: "Communications / 911 Center",
        accentColor: Color(red: 0.55, green: 0.40, blue: 1.00),
        roles: ["Communications Officer", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "lock.fill",
        title: "Corrections",
        subtitle: "Correctional Facilities",
        accentColor: Color(red: 0.65, green: 0.60, blue: 0.50),
        roles: ["Corrections Officer", "Leadership", "Administration", "Peer Support"]
    ),
    AgencyOption(
        icon: "airplane",
        title: "Air Medical",
        subtitle: "Flight EMS / Air Medical Transport",
        accentColor: Color(red: 0.45, green: 0.25, blue: 0.95),
        roles: ["Paramedic", "Paramedic/RN", "RN", "Pilot", "Leadership", "Administration"]
    )
]

// MARK: - Main Onboarding View

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("onboardingRole") private var onboardingRole = ""
    @AppStorage("onboardingAgencyType") private var onboardingAgencyType = ""

    @State private var currentPage = 0
    @State private var step: OnboardingStep = .carousel
    @State private var selectedAgency: AgencyOption? = nil
    @State private var selectedRole: String = ""

    enum OnboardingStep { case carousel, agencyPick, rolePick, shiftPick, profileSetup }

    var body: some View {
        ZStack {
            switch step {
            case .carousel:
                CarouselView(currentPage: $currentPage, onFinish: {
                    withAnimation(.spring(response: 0.45)) { step = .agencyPick }
                })
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            case .agencyPick:
                AgencyPickView(onSelect: { agency in
                    selectedAgency = agency
                    withAnimation(.spring(response: 0.45)) { step = .rolePick }
                })
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
            case .rolePick:
                if let agency = selectedAgency {
                    RolePickView(agency: agency, onBack: {
                        withAnimation(.spring(response: 0.45)) { step = .agencyPick }
                    }, onComplete: { role in
                        selectedRole = role
                        withAnimation(.spring(response: 0.45)) { step = .shiftPick }
                    })
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                }
            case .shiftPick:
                if let agency = selectedAgency {
                    ShiftPickView(agency: agency, onBack: {
                        withAnimation(.spring(response: 0.45)) { step = .rolePick }
                    }, onComplete: { shift in
                        ShiftConfig.shared.myShift = shift
                        ShiftConfig.shared.shift = shift
                        withAnimation(.spring(response: 0.45)) { step = .profileSetup }
                    })
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                }
            case .profileSetup:
                if let agency = selectedAgency {
                    ProfileSetupView(agency: agency, onBack: {
                        withAnimation(.spring(response: 0.45)) { step = .shiftPick }
                    }, onComplete: { age in
                        onboardingAgencyType = selectedAgency?.title ?? ""
                        onboardingRole = selectedRole
                        AppState.shared.agencyType = selectedAgency?.title ?? ""
                        AppState.shared.specificRole = selectedRole
                        AppState.shared.employeeAge = age
                        withAnimation(.spring(response: 0.5)) { hasCompletedOnboarding = true }
                    })
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                }
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: step)
    }
}

// MARK: - Carousel View

private struct CarouselView: View {
    @Binding var currentPage: Int
    let onFinish: () -> Void

    var body: some View {
        let page = pages[currentPage]
        ZStack(alignment: .bottom) {
            LinearGradient(colors: page.gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.55), value: currentPage)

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
                dotsRow.padding(.bottom, 24)
                bottomButton(page: page)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .gesture(DragGesture().onEnded { val in
            if val.translation.width < -50 && currentPage < pages.count - 1 {
                withAnimation(.spring(response: 0.4)) { currentPage += 1 }
            } else if val.translation.width > 50 && currentPage > 0 {
                withAnimation(.spring(response: 0.4)) { currentPage -= 1 }
            }
        })
    }

    private func heroSection(page: OnboardingPage) -> some View {
        VStack(spacing: 28) {
            Text(page.badge)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2.5)
                .foregroundStyle(page.accentColor)
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(page.accentColor.opacity(0.15), in: Capsule())
                .overlay(Capsule().stroke(page.accentColor.opacity(0.35), lineWidth: 1))
            ZStack {
                Circle().fill(page.accentColor.opacity(0.12)).frame(width: 130, height: 130)
                Circle().stroke(page.accentColor.opacity(0.30), lineWidth: 1.5).frame(width: 130, height: 130)
                Image(systemName: page.icon)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundStyle(page.accentColor)
                    .symbolEffect(.pulse, options: .repeating)
            }
            VStack(spacing: 10) {
                Text(page.title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(page.subtitle)
                    .font(.system(size: 16))
                    .foregroundStyle(.white.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            VStack(alignment: .leading, spacing: 10) {
                ForEach(page.bullets, id: \.self) { bullet in
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(page.accentColor).font(.system(size: 16))
                        Text(bullet)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
            }
            .padding(.horizontal, 40)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .id(currentPage)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)))
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: currentPage)
    }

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

    private func bottomButton(page: OnboardingPage) -> some View {
        let isLast = currentPage == pages.count - 1
        return Button {
            if isLast { onFinish() }
            else { withAnimation(.spring(response: 0.4)) { currentPage += 1 } }
        } label: {
            HStack(spacing: 8) {
                Text(isLast ? "Choose Your Agency" : "Continue")
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: isLast ? "building.2.fill" : "arrow.right")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(isLast ? Color(red: 0.04, green: 0.09, blue: 0.16) : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(isLast ? page.accentColor : page.accentColor.opacity(0.22))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(page.accentColor.opacity(isLast ? 0 : 0.55), lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .animation(.spring(response: 0.35), value: currentPage)
    }
}

// MARK: - Agency Pick View

private struct AgencyPickView: View {
    let onSelect: (AgencyOption) -> Void
    @State private var selected: AgencyOption? = nil
    private let teal = Color(red: 0.18, green: 0.83, blue: 0.75)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.04, green: 0.09, blue: 0.16),
                                    Color(red: 0.05, green: 0.18, blue: 0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            Circle().fill(teal.opacity(0.10))
                .frame(width: 300, height: 300).blur(radius: 50)
                .offset(x: -80, y: -200)

            VStack(spacing: 0) {
                headerBlock
                    .padding(.top, 56)
                    .padding(.bottom, 28)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(agencyOptions) { agency in
                            AgencyCard(agency: agency, isSelected: selected?.id == agency.id) {
                                withAnimation(.spring(response: 0.3)) { selected = agency }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }

                continueButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 44)
            }
        }
    }

    private var headerBlock: some View {
        VStack(spacing: 8) {
            Text("YOUR AGENCY")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .tracking(2.5).foregroundStyle(teal)
            Text("I work for...")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Select your agency type to personalise\nShiftShield for your discipline.")
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.60))
                .multilineTextAlignment(.center)
        }
    }

    private var continueButton: some View {
        Button {
            if let agency = selected { onSelect(agency) }
        } label: {
            HStack(spacing: 8) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: "arrow.right")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(Color(red: 0.04, green: 0.09, blue: 0.16))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(teal)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .opacity(selected == nil ? 0.4 : 1.0)
        .animation(.spring(response: 0.3), value: selected?.id)
        .disabled(selected == nil)
    }
}

private struct AgencyCard: View {
    let agency: AgencyOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(agency.accentColor.opacity(isSelected ? 0.30 : 0.12))
                        .frame(width: 46, height: 46)
                    Image(systemName: agency.icon)
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(agency.accentColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(agency.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(agency.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? agency.accentColor : .white.opacity(0.25))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? agency.accentColor.opacity(0.12) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isSelected ? agency.accentColor.opacity(0.60) : Color.white.opacity(0.10), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Role Pick View

private struct RolePickView: View {
    let agency: AgencyOption
    let onBack: () -> Void
    let onComplete: (String) -> Void
    @State private var selected: String = ""

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.04, green: 0.09, blue: 0.16),
                                    Color(red: 0.05, green: 0.18, blue: 0.25)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            Circle().fill(agency.accentColor.opacity(0.10))
                .frame(width: 300, height: 300).blur(radius: 50)
                .offset(x: 80, y: -200)

            VStack(spacing: 0) {
                // Back + header
                VStack(spacing: 8) {
                    HStack {
                        Button(action: onBack) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 14, weight: .semibold))
                                Text("Back")
                                    .font(.system(size: 15, weight: .medium))
                            }
                            .foregroundStyle(agency.accentColor)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)

                    VStack(spacing: 6) {
                        // Agency pill badge
                        HStack(spacing: 6) {
                            Image(systemName: agency.icon)
                                .font(.system(size: 11, weight: .bold))
                            Text(agency.title.uppercased())
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .tracking(2.0)
                        }
                        .foregroundStyle(agency.accentColor)
                        .padding(.horizontal, 12).padding(.vertical, 5)
                        .background(agency.accentColor.opacity(0.15), in: Capsule())
                        .overlay(Capsule().stroke(agency.accentColor.opacity(0.35), lineWidth: 1))

                        Text("Your Role")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Select your specific position within\nyour agency.")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.60))
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, 56)
                .padding(.bottom, 28)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(agency.roles, id: \.self) { role in
                            RoleCard(
                                icon: iconFor(role: role),
                                title: role,
                                subtitle: subtitleFor(role: role),
                                accentColor: agency.accentColor,
                                isSelected: selected == role
                            ) {
                                withAnimation(.spring(response: 0.3)) { selected = role }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }

                Button {
                    onComplete(selected.isEmpty ? (agency.roles.first ?? "") : selected)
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
                    .background(agency.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 44)
                .opacity(selected.isEmpty ? 0.4 : 1.0)
                .animation(.spring(response: 0.3), value: selected)
                .disabled(selected.isEmpty)
            }
        }
    }

    private func iconFor(role: String) -> String {
        switch role {
        case "EMT / AEMT / Paramedic": return "cross.case.fill"
        case "Fire Fighter":           return "flame.fill"
        case "Police Officer":         return "shield.fill"
        case "Communications Officer": return "antenna.radiowaves.left.and.right"
        case "Corrections Officer":    return "lock.fill"
        case "Leadership":             return "star.fill"
        case "Administration":         return "building.columns.fill"
        case "Peer Support":           return "person.2.fill"
        case "Paramedic":              return "cross.case.fill"
        case "Paramedic/RN":           return "staroflife.fill"
        case "RN":                     return "heart.fill"
        case "Pilot":                  return "airplane"
        default:                       return "person.fill"
        }
    }

    private func subtitleFor(role: String) -> String {
        switch role {
        case "EMT / AEMT / Paramedic": return "Field operations, patient care & readiness"
        case "Fire Fighter":           return "Fire suppression, rescue & readiness"
        case "Police Officer":         return "Patrol, enforcement & field operations"
        case "Communications Officer": return "911 dispatch, call routing & incident comms"
        case "Corrections Officer":    return "Facility security & inmate management"
        case "Leadership":             return "Crew oversight, anonymous wellness trends"
        case "Administration":         return "Agency-wide analytics & deployment"
        case "Peer Support":           return "Crew support & resource routing"
        case "Paramedic":              return "Flight medic, patient care & air transport"
        case "Paramedic/RN":           return "Dual-licensed flight clinician"
        case "RN":                     return "Flight nurse, critical care transport"
        case "Pilot":                  return "Aircraft operations & crew coordination"
        default:                       return ""
        }
    }
}

private struct RoleCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(accentColor.opacity(isSelected ? 0.30 : 0.12))
                        .frame(width: 46, height: 46)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(accentColor)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? accentColor : .white.opacity(0.25))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? accentColor.opacity(0.12) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isSelected ? accentColor.opacity(0.60) : Color.white.opacity(0.10), lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Shift Pick View

private struct ShiftPickView: View {
    let agency: AgencyOption
    let onBack: () -> Void
    let onComplete: (ShiftIdentifier) -> Void
    @State private var selected: ShiftIdentifier? = nil

    private let bg1 = Color(red: 0.04, green: 0.09, blue: 0.16)
    private let bg2 = Color(red: 0.05, green: 0.18, blue: 0.25)

    var body: some View {
        ZStack {
            LinearGradient(colors: [bg1, bg2], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            Circle().fill(agency.accentColor.opacity(0.10))
                .frame(width: 300, height: 300).blur(radius: 50).offset(x: -80, y: -200)

            VStack(spacing: 0) {
                headerBlock.padding(.top, 56).padding(.bottom, 28)
                shiftCards.padding(.horizontal, 24)
                schedulePreview.padding(.horizontal, 24).padding(.top, 16)
                Spacer()
                continueButton.padding(.horizontal, 24).padding(.bottom, 44)
            }
        }
    }

    private var headerBlock: some View {
        VStack(spacing: 8) {
            HStack {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left").font(.system(size: 14, weight: .semibold))
                        Text("Back").font(.system(size: 15, weight: .medium))
                    }.foregroundStyle(agency.accentColor)
                }
                Spacer()
            }.padding(.horizontal, 24)
            Text("YOUR SHIFT").font(.system(size: 11, weight: .bold, design: .rounded)).tracking(2.5).foregroundStyle(agency.accentColor)
            Text("Which shift are you on?").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Text("We'll use the Berkeley schedule to\nhighlight your shift days on the calendar.")
                .font(.system(size: 15)).foregroundStyle(.white.opacity(0.60)).multilineTextAlignment(.center)
        }
    }

    private var shiftCards: some View {
        VStack(spacing: 10) {
            ForEach(ShiftIdentifier.allCases) { shift in
                shiftCard(shift)
            }
        }
    }

    private func shiftCard(_ shift: ShiftIdentifier) -> some View {
        let isSelected = selected == shift
        let nextDate = BerkeleyShiftSchedule.dates(for: shift).first ?? .now
        let fmt = DateFormatter(); fmt.dateFormat = "MMM d"
        return Button { withAnimation(.spring(response: 0.3)) { selected = shift } } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(shift.color.opacity(isSelected ? 0.35 : 0.15)).frame(width: 46, height: 46)
                    Text(shift.rawValue).font(.system(size: 22, weight: .black, design: .rounded)).foregroundStyle(shift.color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(shift.label).font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    Text("Next: \(fmt.string(from: nextDate))").font(.system(size: 12)).foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20)).foregroundStyle(isSelected ? shift.color : .white.opacity(0.25))
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? shift.color.opacity(0.12) : Color.white.opacity(0.05))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isSelected ? shift.color.opacity(0.60) : Color.white.opacity(0.10), lineWidth: 1.5))
            )
        }.buttonStyle(.plain)
    }

    private var schedulePreview: some View {
        Group {
            if let s = selected {
                schedulePreviewContent(for: s)
            }
        }
    }

    private func schedulePreviewContent(for s: ShiftIdentifier) -> some View {
        let dates = BerkeleyShiftSchedule.dates(for: s).prefix(5)
        let fmt = DateFormatter()
        fmt.dateFormat = "EEE, MMM d"
        return VStack(alignment: .leading, spacing: 8) {
            Text("Upcoming shifts this month")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.60))
            ForEach(Array(dates), id: \.self) { d in
                HStack(spacing: 8) {
                    Circle().fill(s.color).frame(width: 6, height: 6)
                    Text(fmt.string(from: d))
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.80))
                }
            }
        }
        .padding(14)
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var continueButton: some View {
        Button { if let s = selected { onComplete(s) } } label: {
            HStack(spacing: 8) {
                Text("Continue").font(.system(size: 17, weight: .semibold))
                Image(systemName: "arrow.right").font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(Color(red: 0.04, green: 0.09, blue: 0.16))
            .frame(maxWidth: .infinity).padding(.vertical, 17)
            .background(selected != nil ? (selected?.color ?? agency.accentColor) : agency.accentColor.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .opacity(selected == nil ? 0.5 : 1.0)
        .animation(.spring(response: 0.3), value: selected?.id)
        .disabled(selected == nil)
    }
}

// MARK: - Profile Setup View (Age)

private struct ProfileSetupView: View {
    let agency: AgencyOption
    let onBack: () -> Void
    let onComplete: (Int) -> Void
    @State private var age: Double = 32

    private let bg1 = Color(red: 0.04, green: 0.09, blue: 0.16)
    private let bg2 = Color(red: 0.05, green: 0.18, blue: 0.25)

    private var ageFatigueNote: String {
        let a = Int(age)
        if a < 30 { return "Younger responders recover faster but may underestimate fatigue cues." }
        if a < 45 { return "Peak operational readiness range. Fatigue scores calibrated to shift length." }
        if a < 55 { return "Recovery time increases slightly. Sleep quality weighs more in your score." }
        return "Extended shifts carry higher fatigue risk. Extra rest bonuses applied to your score."
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [bg1, bg2], startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            Circle().fill(agency.accentColor.opacity(0.10)).frame(width: 300, height: 300).blur(radius: 50).offset(x: 80, y: -200)

            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    HStack {
                        Button(action: onBack) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left").font(.system(size: 14, weight: .semibold))
                                Text("Back").font(.system(size: 15, weight: .medium))
                            }.foregroundStyle(agency.accentColor)
                        }
                        Spacer()
                    }.padding(.horizontal, 24)
                    Text("YOUR PROFILE").font(.system(size: 11, weight: .bold, design: .rounded)).tracking(2.5).foregroundStyle(agency.accentColor)
                    Text("One more thing").font(.system(size: 32, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Your age helps ShiftShield calibrate\nfatigue and readiness scores accurately.")
                        .font(.system(size: 15)).foregroundStyle(.white.opacity(0.60)).multilineTextAlignment(.center)
                }
                .padding(.top, 56).padding(.bottom, 40)

                VStack(spacing: 20) {
                    ZStack {
                        Circle().fill(agency.accentColor.opacity(0.12)).frame(width: 120, height: 120)
                        VStack(spacing: 2) {
                            Text("\(Int(age))").font(.system(size: 48, weight: .black, design: .rounded)).foregroundStyle(agency.accentColor)
                            Text("years old").font(.system(size: 13)).foregroundStyle(.white.opacity(0.60))
                        }
                    }
                    Slider(value: $age, in: 18...70, step: 1).tint(agency.accentColor).padding(.horizontal, 40)
                    HStack {
                        Text("18").font(.caption).foregroundStyle(.white.opacity(0.40))
                        Spacer()
                        Text("70").font(.caption).foregroundStyle(.white.opacity(0.40))
                    }.padding(.horizontal, 44)
                }
                .padding(.horizontal, 24)

                Text(ageFatigueNote)
                    .font(.system(size: 13)).foregroundStyle(.white.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32).padding(.top, 20)
                    .padding(16)
                    .background(.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal, 24).padding(.top, 16)

                Spacer()

                Button { onComplete(Int(age)) } label: {
                    HStack(spacing: 8) {
                        Text("Enter ShiftShield").font(.system(size: 17, weight: .semibold))
                        Image(systemName: "chevron.right.2").font(.system(size: 14, weight: .bold))
                    }
                    .foregroundStyle(Color(red: 0.04, green: 0.09, blue: 0.16))
                    .frame(maxWidth: .infinity).padding(.vertical, 17)
                    .background(agency.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 24).padding(.bottom, 44)
            }
        }
    }
}
