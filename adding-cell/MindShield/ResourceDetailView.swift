import SwiftUI

// MARK: - Main Resource Detail Router

struct ResourceDetailView: View {
    let resource: WellnessResource
    @EnvironmentObject private var state: AppState

    var body: some View {
        switch resource.title {
        case "Find a Therapist":
            TherapistDirectoryView()
        case "Financial Stability":
            FinancialResourcesView()
        case "Self-Assessments":
            SelfAssessmentsListView()
        case "Substance Support":
            SubstanceResourcesView()
        case "Butler County EAP":
            EAPView()
        case "Butler County Peer Support":
            PeerSupportView()
        case "CBT Techniques":
            CBTView()
        case "Habit & Mood Insights":
            HabitInsightsView().environmentObject(state)
        case "Wellness Trends":
            WellnessTrendsView().environmentObject(state)
        default:
            GenericResourceDetailView(resource: resource)
        }
    }
}

// MARK: - Generic Detail (existing contacts / anxiety)

struct GenericResourceDetailView: View {
    let resource: WellnessResource

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    if let detail = resource.detail {
                        descriptionCard(detail)
                        if !detail.techniques.isEmpty { techniquesSection(detail.techniques) }
                        if detail.phone != nil || detail.website != nil || detail.email != nil {
                            contactSection(detail)
                        }
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle(resource.title)
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func descriptionCard(_ detail: ResourceDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(namedColor(resource.color).opacity(0.15))
                        .frame(width: 48, height: 48)
                    Image(systemName: resource.icon)
                        .font(.title3)
                        .foregroundStyle(namedColor(resource.color))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(resource.title).font(.headline)
                    Text(resource.subtitle).font(.caption).foregroundStyle(AppColors.subtleText)
                }
            }
            Text(detail.description)
                .font(.body).foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func techniquesSection(_ techniques: [AnxietyTechnique]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Techniques").font(.headline).padding(.horizontal, 4)
            ForEach(techniques) { t in techniqueCard(t) }
        }
    }

    private func techniqueCard(_ t: AnxietyTechnique) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: t.icon).font(.headline).foregroundStyle(AppColors.accent).frame(width: 28)
                Text(t.title).font(.subheadline).fontWeight(.semibold)
                Spacer()
                Label(t.durationLabel, systemImage: "clock").font(.caption2).foregroundStyle(AppColors.subtleText)
            }
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(t.steps.enumerated()), id: \.offset) { i, step in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(i + 1)").font(.caption).fontWeight(.bold).foregroundStyle(.white)
                            .frame(width: 20, height: 20).background(AppColors.accent).clipShape(Circle())
                        Text(step).font(.caption).foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func contactSection(_ detail: ResourceDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Contact").font(.headline).padding(.horizontal, 4)
            VStack(spacing: 0) {
                if let phone = detail.phone {
                    contactRow(icon: "phone.fill", label: "Phone", value: phone,
                               url: URL(string: "tel://\(phone.filter { $0.isNumber })"))
                    Divider().padding(.leading, 52)
                }
                if let website = detail.website {
                    contactRow(icon: "globe", label: "Website", value: websiteDisplay(website),
                               url: URL(string: website))
                    if detail.email != nil { Divider().padding(.leading, 52) }
                }
                if let email = detail.email {
                    contactRow(icon: "envelope.fill", label: "Email", value: email,
                               url: URL(string: "mailto:\(email)"))
                }
            }
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func contactRow(icon: String, label: String, value: String, url: URL?) -> some View {
        Group {
            if let url {
                Link(destination: url) {
                    contactRowContent(icon: icon, label: label, value: value)
                }
                .buttonStyle(.plain)
            } else {
                contactRowContent(icon: icon, label: label, value: value)
            }
        }
    }

    private func contactRowContent(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.subheadline).foregroundStyle(AppColors.accent).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(AppColors.subtleText)
                Text(value).font(.subheadline).foregroundStyle(AppColors.accent)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(AppColors.subtleText)
        }
        .padding(.horizontal, 18).padding(.vertical, 14)
    }

    private func websiteDisplay(_ url: String) -> String {
        url.replacingOccurrences(of: "https://www.", with: "").replacingOccurrences(of: "https://", with: "")
    }

    private func namedColor(_ name: String) -> Color {
        switch name {
        case "AccentTeal":    return AppColors.accent
        case "PositiveGreen": return AppColors.positiveGreen
        case "WarningAmber":  return AppColors.warningAmber
        case "HeavyRed":      return AppColors.heavyRed
        case "PurpleVibe":    return Color.purple
        case "BlueCalm":      return Color.blue
        default:              return AppColors.accent
        }
    }
}

// MARK: - Therapist Directory

struct TherapistDirectoryView: View {
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerBanner(
                        icon: "brain.head.profile",
                        color: Color.purple,
                        title: "Find a Therapist",
                        body: "Finding a therapist who understands first responder culture dramatically improves outcomes. These directories let you filter by specialty, insurance, and location."
                    )
                    ForEach(SampleData.therapistResources) { res in
                        therapistCard(res)
                    }
                    crisisFootnote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Find a Therapist")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func therapistCard(_ res: TherapistResource) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.purple.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: res.icon)
                        .font(.subheadline)
                        .foregroundStyle(Color.purple)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(res.name).font(.subheadline).fontWeight(.semibold)
                    if let note = res.specialNote {
                        Label(note, systemImage: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(AppColors.warningAmber)
                    }
                }
                Spacer()
            }
            Text(res.description)
                .font(.footnote).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: res.website) {
                Link(destination: url) {
                    Label(res.website.replacingOccurrences(of: "https://", with: ""), systemImage: "arrow.up.right.square")
                        .font(.caption).fontWeight(.medium)
                        .foregroundStyle(Color.purple)
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var crisisFootnote: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "phone.badge.plus.fill").font(.footnote).foregroundStyle(AppColors.heavyRed)
                Text("If you are in immediate crisis, please call one of these confidential first-responder lines:")
                    .font(.footnote).foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(alignment: .leading, spacing: 6) {
                if let url988 = URL(string: "tel://988") {
                    Link(destination: url988) {
                        Label("988 — Suicide & Crisis Lifeline", systemImage: "phone.fill")
                            .font(.caption).fontWeight(.semibold)
                            .foregroundStyle(AppColors.heavyRed)
                    }
                }
                if let urlSafe = URL(string: "tel://12064593020") {
                    Link(destination: urlSafe) {
                        Label("Safe Call Now: 1-206-459-3020 (24/7)", systemImage: "phone.fill")
                            .font(.caption).fontWeight(.semibold)
                            .foregroundStyle(AppColors.heavyRed)
                    }
                }
            }
            .padding(.leading, 24)
        }
        .padding(14)
        .background(AppColors.heavyRed.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Financial Resources

struct FinancialResourcesView: View {
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerBanner(
                        icon: "dollarsign.circle.fill",
                        color: AppColors.positiveGreen,
                        title: "Financial Stability",
                        body: "Financial stress is one of the top contributors to burnout. These resources offer free or low-cost counseling, emergency funds, and planning tools built for first responders."
                    )
                    ForEach(SampleData.financialResources) { res in
                        financialCard(res)
                    }
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Financial Stability")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func financialCard(_ res: FinancialResource) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AppColors.positiveGreen.opacity(0.12))
                        .frame(width: 40, height: 40)
                    Image(systemName: res.icon)
                        .font(.subheadline)
                        .foregroundStyle(AppColors.positiveGreen)
                }
                Text(res.name).font(.subheadline).fontWeight(.semibold)
                Spacer()
            }
            Text(res.description)
                .font(.footnote).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                if let url = URL(string: res.website) {
                    Link(destination: url) {
                        Label(res.website.replacingOccurrences(of: "https://", with: "").replacingOccurrences(of: "www.", with: ""), systemImage: "globe")
                            .font(.caption).fontWeight(.medium)
                            .foregroundStyle(AppColors.positiveGreen)
                    }
                }
                if let phone = res.phone, let url = URL(string: "tel://\(phone.filter { $0.isNumber })") {
                    Link(destination: url) {
                        Label(phone, systemImage: "phone.fill")
                            .font(.caption).fontWeight(.medium)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

// MARK: - Self-Assessments List

struct SelfAssessmentsListView: View {
    @State private var selectedAssessment: SelfAssessment?
    private let assessments = SampleData.selfAssessments

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    headerBanner(
                        icon: "checkmark.rectangle.fill",
                        color: Color.blue,
                        title: "Wellbeing Self-Assessments",
                        body: "These clinically validated tools help you understand your current mental health status. All results are private and stored only on your device."
                    )
                    ForEach(assessments) { assessment in
                        assessmentCard(assessment)
                    }
                    disclaimerFootnote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Self-Assessments")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(item: $selectedAssessment) { a in
            SelfAssessmentView(assessment: a)
        }
    }

    private func assessmentCard(_ a: SelfAssessment) -> some View {
        let color = namedColor(a.color)
        return Button { selectedAssessment = a } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(color.opacity(0.14))
                        .frame(width: 50, height: 50)
                    Image(systemName: a.icon)
                        .font(.title3)
                        .foregroundStyle(color)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(a.title).font(.headline).foregroundStyle(.primary)
                    Text(a.subtitle).font(.caption).foregroundStyle(AppColors.subtleText)
                    Label("\(a.questions.count) questions", systemImage: "list.number")
                        .font(.caption2).foregroundStyle(color)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(AppColors.subtleText)
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var disclaimerFootnote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lock.shield.fill").font(.footnote).foregroundStyle(AppColors.accent)
            Text("Your assessment results are never uploaded. They are stored privately on your device only. These tools screen for symptoms — they do not provide a diagnosis.")
                .font(.footnote).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func namedColor(_ name: String) -> Color {
        switch name {
        case "AccentTeal":    return AppColors.accent
        case "PositiveGreen": return AppColors.positiveGreen
        case "WarningAmber":  return AppColors.warningAmber
        case "HeavyRed":      return AppColors.heavyRed
        case "BlueCalm":      return Color.blue
        default:              return AppColors.accent
        }
    }
}

// MARK: - Shared Header Banner

@ViewBuilder
private func headerBanner(icon: String, color: Color, title: String, body: String) -> some View {
    HStack(alignment: .top, spacing: 14) {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color.opacity(0.14))
                .frame(width: 48, height: 48)
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
        }
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(body).font(.footnote).foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(AppColors.cardBackground)
    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
}
