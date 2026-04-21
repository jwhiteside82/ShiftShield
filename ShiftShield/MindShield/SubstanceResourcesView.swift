import SwiftUI

// MARK: - Substance Resources Hub

struct SubstanceResourcesView: View {
    @State private var showAuditSurvey = false
    @State private var expandedSection: SubstanceSection? = .national

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    heroBanner
                    auditCard
                    sectionCard(.national)
                    sectionCard(.firstResponder)
                    sectionCard(.local)
                    crisisRow
                    privacyNote
                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .background(AppColors.surfaceBackground.ignoresSafeArea())
            .navigationTitle("Substance Support")
            .navigationBarTitleDisplayMode(.large)
        }
        .sheet(isPresented: $showAuditSurvey) {
            AuditCSurveyView()
        }
    }

    // MARK: - Hero

    private var heroBanner: some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.indigo.opacity(0.14))
                    .frame(width: 48, height: 48)
                Image(systemName: "hand.raised.fill")
                    .font(.title3)
                    .foregroundStyle(Color.indigo)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("You Are Not Alone")
                    .font(.headline)
                Text("First responders face elevated risk for substance use due to occupational stress, trauma exposure, and shift work. Reaching out is a sign of strength — these resources are confidential and judgment-free.")
                    .font(.footnote)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - AUDIT-C Card

    private var auditCard: some View {
        Button { showAuditSurvey = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.orange.opacity(0.14))
                        .frame(width: 50, height: 50)
                    Image(systemName: "list.clipboard.fill")
                        .font(.title3)
                        .foregroundStyle(Color.orange)
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("AUDIT-C Alcohol Survey")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text("Optional")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.orange)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.14))
                            .clipShape(Capsule())
                    }
                    Text("3 questions · Private · Identifies alcohol risk level")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                    Label("Results stored on device only", systemImage: "lock.fill")
                        .font(.caption2)
                        .foregroundStyle(AppColors.subtleText)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(AppColors.subtleText)
            }
            .padding(16)
            .background(AppColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Collapsible Section

    private func sectionCard(_ section: SubstanceSection) -> some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) {
                    expandedSection = expandedSection == section ? nil : section
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: section.icon)
                        .font(.subheadline)
                        .foregroundStyle(Color.indigo)
                        .frame(width: 24)
                    Text(section.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: expandedSection == section ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            if expandedSection == section {
                Divider().padding(.horizontal, 16)
                VStack(spacing: 0) {
                    ForEach(section.resources) { res in
                        substanceResourceRow(res)
                        if res.id != section.resources.last?.id {
                            Divider().padding(.leading, 60)
                        }
                    }
                }
            }
        }
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func substanceResourceRow(_ res: SubstanceResource) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(Color.indigo.opacity(0.10))
                        .frame(width: 36, height: 36)
                    Image(systemName: res.icon)
                        .font(.footnote)
                        .foregroundStyle(Color.indigo)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(res.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    if let tag = res.tag {
                        Text(tag)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundStyle(Color.indigo)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.indigo.opacity(0.10))
                            .clipShape(Capsule())
                    }
                }
                Spacer()
            }
            Text(res.description)
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                if let phone = res.phone, let url = URL(string: "tel://\(phone.filter { $0.isNumber })") {
                    Link(destination: url) {
                        Label(phone, systemImage: "phone.fill")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(Color.indigo)
                    }
                }
                if let web = res.website, let url = URL(string: web) {
                    Link(destination: url) {
                        Label(web.replacingOccurrences(of: "https://", with: "").replacingOccurrences(of: "www.", with: ""), systemImage: "globe")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(AppColors.accent)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    // MARK: - Crisis Row

    private var crisisRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "phone.badge.plus.fill")
                    .font(.footnote)
                    .foregroundStyle(AppColors.heavyRed)
                Text("If you or someone you know is in immediate danger, call 911. For 24/7 confidential substance crisis support:")
                    .font(.footnote)
                    .foregroundStyle(AppColors.subtleText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 16) {
                if let url = URL(string: "tel://18006624357") {
                    Link(destination: url) {
                        Label("SAMHSA: 1-800-662-4357", systemImage: "phone.fill")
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

    // MARK: - Privacy Note

    private var privacyNote: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lock.shield.fill")
                .font(.footnote)
                .foregroundStyle(AppColors.accent)
            Text("Survey results and any notes are stored **only on your device** and are never shared. Seeking help does not affect your employment status.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppColors.accent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Section Enum

enum SubstanceSection: String, Identifiable, Equatable {
    case national, firstResponder, local
    var id: String { rawValue }

    var title: String {
        switch self {
        case .national:        return "National Resources"
        case .firstResponder:  return "First Responder–Specific"
        case .local:           return "Local & State Resources"
        }
    }
    var icon: String {
        switch self {
        case .national:        return "globe.americas.fill"
        case .firstResponder:  return "shield.lefthalf.filled"
        case .local:           return "mappin.and.ellipse"
        }
    }
    var resources: [SubstanceResource] {
        switch self {
        case .national:        return SubstanceData.national
        case .firstResponder:  return SubstanceData.firstResponder
        case .local:           return SubstanceData.local
        }
    }
}

// MARK: - AUDIT-C Survey

struct AuditCSurveyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var answers: [Int] = [-1, -1, -1]
    @State private var showResult = false

    private let questions: [(String, [String])] = [
        ("How often do you have a drink containing alcohol?",
         ["Never (0)", "Monthly or less (1)", "2–4 times/month (2)", "2–3 times/week (3)", "4+ times/week (4)"]),
        ("How many standard drinks do you have on a typical day when you are drinking?",
         ["1–2 (0)", "3–4 (1)", "5–6 (2)", "7–9 (3)", "10+ (4)"]),
        ("How often do you have 6 or more drinks on one occasion?",
         ["Never (0)", "Less than monthly (1)", "Monthly (2)", "Weekly (3)", "Daily or almost daily (4)"]),
    ]

    private var score: Int { answers.filter { $0 >= 0 }.reduce(0, +) }
    private var allAnswered: Bool { answers.allSatisfy { $0 >= 0 } }

    var body: some View {
        NavigationStack {
            if showResult {
                auditResultView
            } else {
                auditQuestionsView
            }
        }
    }

    private var auditQuestionsView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                auditHeader
                ForEach(0..<questions.count, id: \.self) { i in
                    auditQuestionCard(index: i)
                }
                submitButton
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
        .navigationTitle("AUDIT-C")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(AppColors.subtleText)
            }
        }
    }

    private var auditHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.orange.opacity(0.14))
                        .frame(width: 44, height: 44)
                    Image(systemName: "list.clipboard.fill")
                        .font(.headline)
                        .foregroundStyle(Color.orange)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Alcohol Use Survey")
                        .font(.headline)
                    Text("AUDIT-C · 3 questions · ~1 minute")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            Text("This optional screening tool helps identify your personal risk level for alcohol misuse. It is based on the validated AUDIT-C instrument used in clinical settings. Your answers are private and never leave your device.")
                .font(.footnote)
                .foregroundStyle(AppColors.subtleText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func auditQuestionCard(index: Int) -> some View {
        let (question, options) = questions[index]
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Text("\(index + 1)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color.orange)
                    .clipShape(Circle())
                Text(question)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 8) {
                ForEach(Array(options.enumerated()), id: \.offset) { i, opt in
                    Button {
                        answers[index] = i
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .stroke(answers[index] == i ? Color.orange : AppColors.subtleText.opacity(0.4), lineWidth: 2)
                                    .frame(width: 20, height: 20)
                                if answers[index] == i {
                                    Circle()
                                        .fill(Color.orange)
                                        .frame(width: 10, height: 10)
                                }
                            }
                            Text(opt)
                                .font(.subheadline)
                                .foregroundStyle(answers[index] == i ? .primary : AppColors.subtleText)
                            Spacer()
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 14)
                        .background(answers[index] == i ? Color.orange.opacity(0.08) : AppColors.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .animation(.easeInOut(duration: 0.15), value: answers[index])
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var submitButton: some View {
        Button {
            withAnimation { showResult = true }
        } label: {
            Text("View My Risk Level")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(allAnswered ? Color.orange : AppColors.subtleText.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .disabled(!allAnswered)
    }

    // MARK: - Result

    private var auditResultView: some View {
        let result = AuditResult(score: score)
        return ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                resultScoreCard(result)
                recommendationCard(result)
                resourcesForRisk(result)
                retakeRow
                Spacer(minLength: 40)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(AppColors.surfaceBackground.ignoresSafeArea())
        .navigationTitle("Your Results")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundStyle(AppColors.accent)
            }
        }
    }

    private func resultScoreCard(_ result: AuditResult) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(result.color.opacity(0.14))
                    .frame(width: 80, height: 80)
                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(result.color)
                    Text("/ 12")
                        .font(.caption)
                        .foregroundStyle(AppColors.subtleText)
                }
            }
            VStack(spacing: 6) {
                Text(result.label)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(result.color)
                Text(result.sublabel)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.subtleText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func recommendationCard(_ result: AuditResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("What This Means", systemImage: "info.circle.fill")
                .font(.headline)
                .foregroundStyle(result.color)
            Text(result.recommendation)
                .font(.body)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(result.color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func resourcesForRisk(_ result: AuditResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Suggested Next Steps")
                .font(.headline)
                .padding(.horizontal, 4)
            ForEach(result.suggestions, id: \.self) { s in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.accent)
                    Text(s)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var retakeRow: some View {
        Button {
            answers = [-1, -1, -1]
            withAnimation { showResult = false }
        } label: {
            Label("Retake Survey", systemImage: "arrow.counterclockwise")
                .font(.subheadline)
                .foregroundStyle(AppColors.subtleText)
        }
    }
}

// MARK: - AUDIT Result Model

struct AuditResult {
    let score: Int

    var label: String {
        if score <= 2 { return "Low Risk" }
        if score <= 5 { return "Moderate Risk" }
        if score <= 8 { return "High Risk" }
        return "Very High Risk"
    }
    var sublabel: String {
        if score <= 2 { return "Your alcohol use appears to be within low-risk levels." }
        if score <= 5 { return "Some patterns may warrant awareness and monitoring." }
        if score <= 8 { return "Your use pattern suggests an elevated risk level." }
        return "Scores at this level are associated with significant health risks."
    }
    var color: Color {
        if score <= 2 { return AppColors.positiveGreen }
        if score <= 5 { return AppColors.warningAmber }
        return AppColors.heavyRed
    }
    var recommendation: String {
        if score <= 2 {
            return "Your drinking pattern is considered low risk. Continue monitoring periodically and be aware that stress and shift work can gradually increase consumption over time."
        }
        if score <= 5 {
            return "Your score suggests moderate risk. First responders are especially vulnerable to gradual increases in alcohol use as a coping mechanism. Consider speaking confidentially with a peer support member or counselor."
        }
        if score <= 8 {
            return "Your score indicates a high-risk drinking pattern. This level of use is associated with dependency risk, health complications, and impaired judgment. Confidential support is available and won't affect your employment."
        }
        return "Your score is in the very high risk range. This warrants a confidential conversation with a healthcare provider or substance use counselor as soon as possible. SAMHSA's helpline (1-800-662-4357) is free, confidential, and available 24/7."
    }
    var suggestions: [String] {
        if score <= 2 {
            return [
                "Continue retaking this survey every 30–60 days",
                "Use healthy coping tools like the breathing techniques in MindShield",
                "Maintain awareness of alcohol as a stress response",
            ]
        }
        if score <= 5 {
            return [
                "Talk to a peer support member — it stays confidential",
                "Try tracking drink quantities for two weeks",
                "Contact SAMHSA (1-800-662-4357) for free guidance",
                "Consider alcohol-free shift wind-down alternatives",
            ]
        }
        return [
            "Call SAMHSA helpline: 1-800-662-4357 (free & confidential)",
            "Contact Safe Call Now: 1-206-459-3020 (first responders)",
            "Speak with your EAP (Employee Assistance Program)",
            "Review the First Responder–Specific resources in this app",
            "Consider speaking with your primary care provider",
        ]
    }
}

// MARK: - Substance Resource Model

struct SubstanceResource: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let icon: String
    let phone: String?
    let website: String?
    let tag: String?
}

// MARK: - Substance Data

enum SubstanceData {
    static let national: [SubstanceResource] = [
        SubstanceResource(
            name: "SAMHSA National Helpline",
            description: "Free, confidential, 24/7 treatment referral and information service for individuals and families facing substance use disorders. No insurance required.",
            icon: "phone.fill",
            phone: "1-800-662-4357",
            website: "https://www.samhsa.gov/find-help/national-helpline",
            tag: "24/7 Free & Confidential"
        ),
        SubstanceResource(
            name: "Crisis Text Line",
            description: "Text HOME to 741741 to connect with a trained crisis counselor. Available 24/7 for substance use, mental health, and any crisis situation.",
            icon: "message.fill",
            phone: nil,
            website: "https://www.crisistextline.org",
            tag: "Text HOME to 741741"
        ),
        SubstanceResource(
            name: "Narcotics Anonymous",
            description: "International 12-step fellowship for people in recovery from drug addiction. Meeting finder available online for all 50 states.",
            icon: "person.3.fill",
            phone: "1-818-773-9999",
            website: "https://www.na.org",
            tag: "12-Step Fellowship"
        ),
        SubstanceResource(
            name: "Alcoholics Anonymous",
            description: "Free peer support fellowship for people who struggle with alcohol. Over 2 million members worldwide with meetings in every state.",
            icon: "person.2.fill",
            phone: "1-212-870-3400",
            website: "https://www.aa.org",
            tag: "Alcohol · Peer Support"
        ),
        SubstanceResource(
            name: "SMART Recovery",
            description: "Science-based, secular alternative to 12-step programs. Free in-person and online meetings focused on self-empowerment and behavioral tools.",
            icon: "brain.head.profile",
            phone: "1-440-951-5357",
            website: "https://www.smartrecovery.org",
            tag: "Non-12-Step Option"
        ),
        SubstanceResource(
            name: "NIDA (National Institute on Drug Abuse)",
            description: "Comprehensive educational resources on substance use disorders, treatment options, and evidence-based recovery strategies.",
            icon: "book.fill",
            phone: nil,
            website: "https://www.drugabuse.gov",
            tag: "Educational Resource"
        ),
    ]

    static let firstResponder: [SubstanceResource] = [
        SubstanceResource(
            name: "Safe Call Now",
            description: "A 24/7 confidential referral line staffed by and for first responders. Handles substance use, mental health, and behavioral health crises without employment risk.",
            icon: "shield.fill",
            phone: "1-206-459-3020",
            website: "https://www.safecallnow.org",
            tag: "First Responders Only"
        ),
        SubstanceResource(
            name: "First Responder Support Network",
            description: "Offers residential treatment programs specifically for first responders dealing with substance use and trauma. Peer-led and trauma-informed.",
            icon: "house.fill",
            phone: nil,
            website: "https://www.frsn.org",
            tag: "Residential Treatment"
        ),
        SubstanceResource(
            name: "Badge of Life",
            description: "Mental health program for law enforcement and first responders addressing substance use, suicide prevention, and PTSD through peer-based support.",
            icon: "checkmark.seal.fill",
            phone: nil,
            website: "https://www.badgeoflife.com",
            tag: "Peer-Based Support"
        ),
        SubstanceResource(
            name: "EMS Strong",
            description: "EMS-specific peer support and wellness network with resources for substance use disorders, behavioral health, and occupational stress.",
            icon: "staroflife.fill",
            phone: nil,
            website: "https://www.emsstrong.org",
            tag: "EMS Professionals"
        ),
        SubstanceResource(
            name: "Responder Alliance",
            description: "Connects first responders to confidential substance abuse treatment and recovery programs. Emphasizes career protection and peer-run support.",
            icon: "link.circle.fill",
            phone: "1-833-402-5633",
            website: "https://www.responderalliance.com",
            tag: "Career-Safe Support"
        ),
    ]

    static let local: [SubstanceResource] = [
        SubstanceResource(
            name: "SAMHSA Treatment Locator",
            description: "Find local substance use treatment facilities near you using the official SAMHSA Behavioral Health Treatment Services Locator. Filters by payment type, specialty, and services.",
            icon: "mappin.circle.fill",
            phone: nil,
            website: "https://findtreatment.samhsa.gov",
            tag: "Find Local Treatment"
        ),
        SubstanceResource(
            name: "211 Helpline",
            description: "Dial 2-1-1 to connect with local substance use resources, housing support, and mental health services in your area. Available in most US states.",
            icon: "phone.circle.fill",
            phone: "211",
            website: "https://www.211.org",
            tag: "Local Services · Free"
        ),
        SubstanceResource(
            name: "Kansas Department for Aging & Disability Services",
            description: "Kansas state-specific substance use and behavioral health resources, including crisis line and local treatment referrals for KS residents.",
            icon: "building.columns.fill",
            phone: "1-888-582-3759",
            website: "https://www.kdads.ks.gov/substance-use-disorder",
            tag: "Kansas Residents"
        ),
        SubstanceResource(
            name: "Employee Assistance Program (EAP)",
            description: "Most fire/EMS agencies offer an Employee Assistance Program providing free, confidential counseling sessions, substance use referrals, and crisis support. Check with HR for your agency's EAP provider.",
            icon: "person.badge.shield.checkmark.fill",
            phone: nil,
            website: nil,
            tag: "Contact Your HR/Admin"
        ),
    ]
}
