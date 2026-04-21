import Foundation
import SwiftUI

// MARK: - Mood

enum MoodLevel: Int, CaseIterable, Codable, Identifiable {
    case terrible = 1, poor, okay, good, great
    var id: Int { rawValue }

    var label: String {
        switch self {
        case .terrible: return "Rough"
        case .poor:     return "Low"
        case .okay:     return "Okay"
        case .good:     return "Good"
        case .great:    return "Great"
        }
    }
    var emoji: String {
        switch self {
        case .terrible: return "😔"
        case .poor:     return "😕"
        case .okay:     return "😐"
        case .good:     return "🙂"
        case .great:    return "😊"
        }
    }
    var colorName: String {
        switch self {
        case .terrible: return "HeavyRed"
        case .poor:     return "WarningAmber"
        case .okay:     return "AccentTeal"
        case .good:     return "PositiveGreen"
        case .great:    return "PositiveGreen"
        }
    }
}

struct MoodEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mood: MoodLevel
    let tags: [String]
    let note: String?

    init(id: UUID = UUID(), date: Date = .now, mood: MoodLevel, tags: [String] = [], note: String? = nil) {
        self.id = id
        self.date = date
        self.mood = mood
        self.tags = tags
        self.note = note
    }
}

// MARK: - Check-In

struct WellnessCheckIn: Identifiable, Codable {
    let id: UUID
    let date: Date
    let heaviness: Int      // 1–5 scale
    let teamSupport: Int    // 1–5 scale
    let bandwidth: Int      // 1–5 scale
    let note: String?

    init(id: UUID = UUID(), date: Date = .now, heaviness: Int, teamSupport: Int, bandwidth: Int, note: String? = nil) {
        self.id = id
        self.date = date
        self.heaviness = heaviness
        self.teamSupport = teamSupport
        self.bandwidth = bandwidth
        self.note = note
    }

    var overallScore: Double {
        let raw = Double(heaviness + teamSupport + bandwidth) / 3.0
        return raw
    }
}

// MARK: - Trend Point

struct TrendPoint: Identifiable {
    let id = UUID()
    let day: String
    let score: Double
}

// MARK: - Resource

struct WellnessResource: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let color: String
    var detail: ResourceDetail? = nil
}

struct ResourceDetail {
    let description: String
    let phone: String?
    let website: String?
    let email: String?
    let techniques: [AnxietyTechnique]
}

struct AnxietyTechnique: Identifiable {
    let id = UUID()
    let title: String
    let steps: [String]
    let icon: String
    let durationLabel: String
}

// MARK: - Therapist Resource

struct TherapistResource: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let website: String
    let specialNote: String?
    let icon: String
}

// MARK: - Financial Resource

struct FinancialResource: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let website: String
    let phone: String?
    let icon: String
}

// MARK: - EAP Resource

struct EAPDetail {
    let organization: String
    let description: String
    let phone: String
    let website: String?
    let hours: String
    let services: [String]
}

// MARK: - Peer Support Member

struct PeerSupportMember: Identifiable {
    let id = UUID()
    let name: String
    let role: String?
    let phone: String
}

// MARK: - Resource Category (extended)

enum ResourceCategory: String, CaseIterable, Identifiable {
    case therapists = "Find a Therapist"
    case financial = "Financial Stability"
    case assessments = "Self-Assessments"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .therapists:  return "brain.head.profile"
        case .financial:   return "dollarsign.circle.fill"
        case .assessments: return "checkmark.rectangle.fill"
        }
    }
    var color: String {
        switch self {
        case .therapists:  return "PurpleVibe"
        case .financial:   return "PositiveGreen"
        case .assessments: return "BlueCalm"
        }
    }
    var subtitle: String {
        switch self {
        case .therapists:  return "Directories to find first-responder-friendly therapists"
        case .financial:   return "Tools & organizations to support financial health"
        case .assessments: return "Validated self-assessments for stress, burnout & PTSD"
        }
    }
}

// MARK: - Sample Data

enum SampleData {
    static let weeklyTrend: [TrendPoint] = [
        TrendPoint(day: "Mon", score: 3.8),
        TrendPoint(day: "Tue", score: 3.5),
        TrendPoint(day: "Wed", score: 2.9),
        TrendPoint(day: "Thu", score: 3.2),
        TrendPoint(day: "Fri", score: 2.6),
        TrendPoint(day: "Sat", score: 3.0),
        TrendPoint(day: "Sun", score: 3.4),
    ]

    static let recentCheckIns: [WellnessCheckIn] = [
        WellnessCheckIn(date: Calendar.current.date(byAdding: .hour, value: -2, to: .now)!, heaviness: 3, teamSupport: 4, bandwidth: 3, note: "Busy morning, feeling okay though."),
        WellnessCheckIn(date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!, heaviness: 4, teamSupport: 3, bandwidth: 2, note: "Tough call last night—lingering a bit."),
        WellnessCheckIn(date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!, heaviness: 2, teamSupport: 5, bandwidth: 4),
    ]

    // MARK: Anxiety Techniques

    static let anxietyTechniques: [AnxietyTechnique] = [
        AnxietyTechnique(
            title: "Box Breathing (4-4-4-4)",
            steps: [
                "Inhale slowly through your nose for 4 counts.",
                "Hold your breath for 4 counts.",
                "Exhale slowly through your mouth for 4 counts.",
                "Hold empty for 4 counts. Repeat 4 cycles."
            ],
            icon: "square.dashed",
            durationLabel: "~3 min"
        ),
        AnxietyTechnique(
            title: "5-4-3-2-1 Grounding",
            steps: [
                "Name 5 things you can see around you.",
                "Name 4 things you can physically feel.",
                "Name 3 things you can hear right now.",
                "Name 2 things you can smell.",
                "Name 1 thing you can taste."
            ],
            icon: "hand.raised.fingers.spread",
            durationLabel: "~2 min"
        ),
        AnxietyTechnique(
            title: "Progressive Muscle Relaxation",
            steps: [
                "Starting with your feet, tense each muscle group tightly for 5 sec.",
                "Release the tension completely for 10 sec. Notice the contrast.",
                "Work up through calves, thighs, abdomen, arms, shoulders, face.",
                "Take a slow deep breath after each release."
            ],
            icon: "figure.mind.and.body",
            durationLabel: "~8 min"
        ),
        AnxietyTechnique(
            title: "Tactical Breathing (Combat Breathing)",
            steps: [
                "Inhale through the nose for a count of 4.",
                "Hold for a count of 4.",
                "Exhale through the mouth for a count of 4.",
                "Repeat until your heart rate drops and mind clears."
            ],
            icon: "lungs.fill",
            durationLabel: "~2 min"
        ),
        AnxietyTechnique(
            title: "Cold Water Reset",
            steps: [
                "Splash or run cold water on your wrists, forearms, and face.",
                "This triggers the dive reflex, rapidly slowing heart rate.",
                "Hold ice or a cold pack if water isn't available.",
                "Focus on the physical sensation to break the anxiety loop."
            ],
            icon: "drop.fill",
            durationLabel: "~1 min"
        ),
        AnxietyTechnique(
            title: "Physiological Sigh",
            steps: [
                "Take a normal inhale through the nose.",
                "At the top, sniff in a second quick burst of air.",
                "Exhale fully and slowly through the mouth — as long as you can.",
                "Repeat 1–3 times. Shown to reduce stress within 2 minutes."
            ],
            icon: "wind",
            durationLabel: "~1 min"
        ),
        AnxietyTechnique(
            title: "Body Scan Meditation",
            steps: [
                "Sit or lie down comfortably. Close your eyes and take three slow breaths.",
                "Starting at the top of your head, slowly move attention downward through your body.",
                "Notice any tension, tightness, or discomfort without trying to fix it — just observe.",
                "As you exhale, imagine releasing that tension like steam leaving a valve.",
                "Move through: scalp → jaw → shoulders → chest → arms → abdomen → legs → feet.",
                "Finish with three slow full-body breaths and gently open your eyes."
            ],
            icon: "person.fill",
            durationLabel: "~10 min"
        ),
        AnxietyTechnique(
            title: "Mindfulness Breath Anchor",
            steps: [
                "Find a comfortable position. You don't need to close your eyes.",
                "Bring your attention to the sensation of breathing — air entering, the pause, air leaving.",
                "When your mind wanders (it will), gently return focus to the breath without judgment.",
                "Label distractions briefly: 'thinking,' 'planning,' 'memory,' then return to breathing.",
                "Practice for 5–10 minutes. The goal is not silence — it's noticing and returning."
            ],
            icon: "wind",
            durationLabel: "~5–10 min"
        ),
        AnxietyTechnique(
            title: "Loving-Kindness Meditation (Metta)",
            steps: [
                "Sit quietly and bring to mind someone you care about deeply.",
                "Silently repeat: 'May you be safe. May you be healthy. May you be happy. May you live with ease.'",
                "Now extend the same phrases to yourself: 'May I be safe. May I be healthy...'",
                "Gradually extend to colleagues, strangers, and even difficult people in your life.",
                "Repeat for 5–10 minutes. Research shows this reduces burnout and emotional exhaustion in caregiving roles."
            ],
            icon: "heart.fill",
            durationLabel: "~10 min"
        ),
        AnxietyTechnique(
            title: "Noting Meditation",
            steps: [
                "Sit comfortably and close your eyes. Focus on the breath as your anchor.",
                "When a thought, emotion, or sensation arises, 'note' it with a single word: 'planning,' 'fear,' 'pain,' 'anger.'",
                "Return to the breath after noting. Don't follow the thought — just label and release.",
                "This practice builds metacognitive awareness: you learn to observe your mind without being controlled by it.",
                "Practice 10–15 minutes, especially helpful after high-stress calls."
            ],
            icon: "pencil.circle.fill",
            durationLabel: "~10–15 min"
        ),
        AnxietyTechnique(
            title: "Walking Meditation",
            steps: [
                "Walk slowly in a quiet space — even a short hallway works.",
                "Bring full attention to the physical sensation of each step: heel, arch, toe.",
                "Match your breathing to your steps: inhale for 4 steps, exhale for 4 steps.",
                "When your mind wanders, gently return to the sensation of walking.",
                "This is especially useful when sitting still feels impossible — a common experience after adrenaline-heavy calls."
            ],
            icon: "figure.walk",
            durationLabel: "~5–10 min"
        ),
    ]

    // MARK: Resources

    static let resources: [WellnessResource] = [
        WellnessResource(
            icon: "wind",
            title: "Anxiety Techniques",
            subtitle: "Evidence-based tools to manage stress during or after your shift",
            color: "AccentTeal",
            detail: ResourceDetail(
                description: "Anxiety and acute stress are common in first responder work. These techniques are grounded in evidence and can be used on scene, between calls, or after a tough shift. Pick one and practice it regularly.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: anxietyTechniques
            )
        ),
        WellnessResource(
            icon: "leaf.circle.fill",
            title: "Code Green Campaign",
            subtitle: "First responder mental health advocacy and resources",
            color: "PositiveGreen",
            detail: ResourceDetail(
                description: "The Code Green Campaign is a nonprofit dedicated to first responder mental health through advocacy, awareness, and resources for behavioral health struggles.",
                phone: nil,
                website: "https://www.codegreencampaign.org",
                email: "info@codegreencampaign.org",
                techniques: []
            )
        ),
        WellnessResource(
            icon: "figure.stand.line.dotted.figure.stand",
            title: "Responder Strong",
            subtitle: "Peer support and mental health resources for first responders",
            color: "AccentTeal",
            detail: ResourceDetail(
                description: "Responder Strong provides peer support, mental health resources, and community connection specifically designed for first responders and their families.",
                phone: nil,
                website: "https://www.responderstrong.org",
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "person.2.fill",
            title: "KEMSA Peer Support",
            subtitle: "Kansas EMS Association peer support society",
            color: "WarningAmber",
            detail: ResourceDetail(
                description: "KEMSA Peer Support Society offers confidential peer support services for Kansas EMS professionals dealing with occupational and personal stressors.",
                phone: nil,
                website: "https://www.kemsa.org",
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "phone.circle.fill",
            title: "Safe Call Now",
            subtitle: "24/7 confidential crisis referral line for first responders",
            color: "HeavyRed",
            detail: ResourceDetail(
                description: "Safe Call Now is a 24-hour, confidential, comprehensive crisis referral service for all public safety employees, first responders, and their family members.",
                phone: "1-206-459-3020",
                website: "https://www.safecallnow.org",
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "network",
            title: "FR Support Network",
            subtitle: "First Responder Support Network — residential retreats & peer support",
            color: "AccentTeal",
            detail: ResourceDetail(
                description: "The First Responder Support Network offers residential treatment programs, peer support training, and traumatic stress resources for first responders and their families.",
                phone: nil,
                website: "https://www.frsn.org",
                email: "info@frsn.org",
                techniques: []
            )
        ),
        WellnessResource(
            icon: "building.columns.fill",
            title: "FR Center for Excellence",
            subtitle: "Research-based resources and education for first responders",
            color: "PositiveGreen",
            detail: ResourceDetail(
                description: "The First Responder Center for Excellence provides behavioral health resources, evidence-based research, training, and education to support first responders nationwide.",
                phone: nil,
                website: "https://www.firstrespondercenter.org",
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "brain.head.profile",
            title: "Find a Therapist",
            subtitle: "Directories to find first-responder-friendly mental health providers",
            color: "PurpleVibe",
            detail: ResourceDetail(
                description: "Finding a therapist who understands the unique demands of first responder work makes a significant difference in treatment outcomes. Use these trusted directories to locate providers near you.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "dollarsign.circle.fill",
            title: "Financial Stability",
            subtitle: "Tools and organizations to support your financial wellbeing",
            color: "PositiveGreen",
            detail: ResourceDetail(
                description: "Financial stress is one of the top contributors to occupational burnout. These resources offer free or low-cost financial counseling, emergency funds, and planning tools for first responders.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "checkmark.rectangle.fill",
            title: "Self-Assessments",
            subtitle: "Validated tools to measure stress, burnout, PTSD & overall wellbeing",
            color: "BlueCalm",
            detail: ResourceDetail(
                description: "These clinically validated self-assessments help you understand where you stand. Results are private and stored only on your device. Always consult a professional for diagnosis.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "hand.raised.fill",
            title: "Substance Support",
            subtitle: "National & first-responder resources for substance use + AUDIT-C survey",
            color: "IndigoVibe",
            detail: ResourceDetail(
                description: "First responders face elevated risk for substance use. Confidential national, first-responder-specific, and local resources plus an optional alcohol risk survey.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "building.2.crop.circle.fill",
            title: "Butler County EAP",
            subtitle: "Employee Assistance Program — confidential counseling & support",
            color: "BlueCalm",
            detail: ResourceDetail(
                description: "Butler County Employee Assistance Program provides confidential counseling, referral services, and support for employees and their families.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "person.3.fill",
            title: "Butler County Peer Support",
            subtitle: "Trained peer supporters ready to listen — confidential & voluntary",
            color: "WarningAmber",
            detail: ResourceDetail(
                description: "Butler County Peer Support Team offers confidential, voluntary peer support for first responders dealing with job-related or personal stress.",
                phone: nil,
                website: nil,
                email: nil,
                techniques: []
            )
        ),
        WellnessResource(
            icon: "brain",
            title: "CBT Techniques",
            subtitle: "Cognitive behavioral tools to reshape unhelpful thought patterns",
            color: "IndigoVibe",
            detail: ResourceDetail(
                description: "Evidence-based cognitive behavioral therapy techniques adapted for first responders — including cognitive restructuring, thought defusion, and a guided thought diary.",
                phone: nil, website: nil, email: nil, techniques: []
            )
        ),
        WellnessResource(
            icon: "chart.dots.scatter",
            title: "Habit & Mood Insights",
            subtitle: "See how sleep, hydration & calls shape your emotional patterns",
            color: "PurpleVibe",
            detail: ResourceDetail(
                description: "Personalized insights generated from your own logged data showing how your habits correlate with your mood and resilience.",
                phone: nil, website: nil, email: nil, techniques: []
            )
        ),
        WellnessResource(
            icon: "chart.line.uptrend.xyaxis",
            title: "Wellness Trends",
            subtitle: "Trend-based insights and how to improve mental & physical wellness",
            color: "PositiveGreen",
            detail: ResourceDetail(
                description: "Deep-dive trend analysis of your sleep, mood, and readiness data with personalized recommendations to improve mental and physical wellness.",
                phone: nil, website: nil, email: nil, techniques: []
            )
        ),
    ]

    // MARK: Butler County EAP

    static let butlerCountyEAP = EAPDetail(
        organization: "Butler County EAP",
        description: "The Butler County Employee Assistance Program (EAP) provides free, confidential short-term counseling, crisis intervention, referral services, and follow-up for employees and household family members. All services are strictly confidential and do not affect your employment.",
        phone: "1-800-432-7995",
        website: "https://www.butlercountyks.org",
        hours: "24/7 Crisis Line · Business hours: Mon–Fri 8 AM – 5 PM",
        services: [
            "Short-term confidential counseling (up to 6 sessions)",
            "Mental health & substance abuse referrals",
            "Work-related stress & burnout support",
            "Family and relationship counseling",
            "Critical incident stress debriefing",
            "Financial & legal consultation referrals",
        ]
    )

    // MARK: Butler County Peer Support Members

    static let peerSupportMembers: [PeerSupportMember] = [
        PeerSupportMember(name: "Stuart Funk",        role: "Peer Support Coordinator",           phone: "620-382-5866"),
        PeerSupportMember(name: "Nathan Sturchio",    role: "Asst. Peer Support Coordinator",     phone: "316-323-9539"),
        PeerSupportMember(name: "Rachel Barker",      role: nil,                                  phone: "316-821-8789"),
        PeerSupportMember(name: "Raven McIntosh",     role: nil,                                  phone: "316-390-7135"),
        PeerSupportMember(name: "Kathy Miller",       role: nil,                                  phone: "316-323-4128"),
        PeerSupportMember(name: "Brice Denton",       role: nil,                                  phone: "316-203-0179"),
        PeerSupportMember(name: "J.D. Smith",         role: "Advisor",                            phone: "620-222-2719"),
        PeerSupportMember(name: "Fabian Coker",       role: nil,                                  phone: "316-807-1134"),
        PeerSupportMember(name: "Vanessa Daniels",    role: nil,                                  phone: "316-866-9019"),
        PeerSupportMember(name: "Philip Mathiowetz",  role: nil,                                  phone: "612-867-5969"),
        PeerSupportMember(name: "Patrick Neises",     role: nil,                                  phone: "316-308-2222"),
    ]

    // MARK: Therapist Directories

    static let therapistResources: [TherapistResource] = [
        TherapistResource(
            name: "Psychology Today Therapist Finder",
            description: "The largest online therapist directory. Filter by specialty, insurance, location, and whether the provider has first responder experience.",
            website: "https://www.psychologytoday.com/us/therapists",
            specialNote: "Filter by 'First Responders' under specialty",
            icon: "person.crop.circle.fill.badge.checkmark"
        ),
        TherapistResource(
            name: "Open Path Collective",
            description: "Provides affordable in-office and online sessions ($30–$80) for individuals in financial need. Many therapists specialize in trauma and occupational stress.",
            website: "https://openpathcollective.org",
            specialNote: "Reduced-cost sessions $30–$80",
            icon: "arrow.triangle.2.circlepath.circle.fill"
        ),
        TherapistResource(
            name: "Give an Hour",
            description: "Connects first responders and veterans with mental health providers who volunteer their time. Free sessions available in all 50 states.",
            website: "https://www.giveanhour.org",
            specialNote: "Free sessions for first responders",
            icon: "clock.badge.checkmark.fill"
        ),
        TherapistResource(
            name: "EMDR International Association",
            description: "EMDR (Eye Movement Desensitization & Reprocessing) is highly effective for trauma and PTSD. This directory finds certified EMDR therapists near you.",
            website: "https://www.emdria.org/find-a-therapist",
            specialNote: "Recommended for trauma & PTSD",
            icon: "eye.fill"
        ),
        TherapistResource(
            name: "Therapy for Black Men",
            description: "A directory dedicated to connecting Black men and boys with therapists who specialize in their unique experiences, including first responder stress.",
            website: "https://therapyforblackmen.org",
            specialNote: "Culturally affirming providers",
            icon: "person.fill"
        ),
        TherapistResource(
            name: "National Queer & Trans Therapists",
            description: "A healing justice organization offering a directory of queer and trans therapists who are also BIPOC or allies, including those with first responder experience.",
            website: "https://www.nqttcn.com",
            specialNote: "LGBTQ+ affirming providers",
            icon: "heart.fill"
        ),
    ]

    // MARK: Financial Resources

    static let financialResources: [FinancialResource] = [
        FinancialResource(
            name: "NFCC – Financial Counseling",
            description: "The National Foundation for Credit Counseling offers free and low-cost financial counseling, debt management, and budgeting help through certified counselors nationwide.",
            website: "https://www.nfcc.org",
            phone: "1-800-388-2227",
            icon: "chart.pie.fill"
        ),
        FinancialResource(
            name: "First Responder Financial",
            description: "Financial planning services specifically for first responders. Offers guidance on pension plans, disability coverage, and retirement strategies unique to public safety careers.",
            website: "https://firstresponderfinancial.com",
            phone: nil,
            icon: "shield.lefthalf.filled"
        ),
        FinancialResource(
            name: "AFSCME Financial Assistance",
            description: "AFSCME provides emergency financial assistance, legal services, and benefits counseling for eligible public safety workers facing unexpected hardship.",
            website: "https://www.afscme.org",
            phone: "1-800-232-7236",
            icon: "building.2.fill"
        ),
        FinancialResource(
            name: "SAVEfirst (Soldiers & First Responders)",
            description: "Free financial wellness program offering one-on-one coaching, debt reduction strategies, and savings plans tailored for active first responders.",
            website: "https://www.savefirst.org",
            phone: nil,
            icon: "banknote.fill"
        ),
        FinancialResource(
            name: "IAFF Financial Assistance Fund",
            description: "The International Association of Fire Fighters provides emergency financial assistance to members facing hardship due to illness, injury, or disaster.",
            website: "https://www.iaff.org/resources",
            phone: "1-202-737-8484",
            icon: "flame.fill"
        ),
        FinancialResource(
            name: "Consumer Financial Protection Bureau",
            description: "Free government resources for managing debt, understanding benefits, creating emergency funds, and navigating major financial decisions.",
            website: "https://www.consumerfinance.gov",
            phone: "1-855-411-2372",
            icon: "checkmark.seal.fill"
        ),
    ]

    // MARK: Self Assessments

    static let selfAssessments: [SelfAssessment] = [
        SelfAssessment(
            title: "PHQ-9",
            subtitle: "Patient Health Questionnaire – Depression",
            icon: "cloud.drizzle.fill",
            color: "BlueCalm",
            description: "The PHQ-9 is a widely used 9-question screening tool for depression severity. Takes about 2 minutes to complete.",
            questions: [
                AssessmentQuestion(text: "Little interest or pleasure in doing things?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Feeling down, depressed, or hopeless?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Trouble falling or staying asleep, or sleeping too much?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Feeling tired or having little energy?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Poor appetite or overeating?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Feeling bad about yourself — or that you are a failure or have let yourself or your family down?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Trouble concentrating on things, such as reading the newspaper or watching television?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Moving or speaking so slowly that other people could have noticed? Or being fidgety or restless?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Thoughts that you would be better off dead, or of hurting yourself?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
            ],
            scoring: ScoringGuide(
                ranges: [
                    (label: "Minimal or No Depression", range: 0...4, color: "PositiveGreen",
                     advice: "Your score suggests minimal depressive symptoms. Continue monitoring your wellbeing and maintain healthy routines including sleep, exercise, and social connection."),
                    (label: "Mild Depression", range: 5...9, color: "WarningAmber",
                     advice: "Your score suggests mild depression. Consider talking to a peer support member or a counselor. Lifestyle changes like exercise and consistent sleep can help."),
                    (label: "Moderate Depression", range: 10...14, color: "WarningAmber",
                     advice: "Your score suggests moderate depression. It is recommended you speak with a mental health professional. Effective treatment is available."),
                    (label: "Moderately Severe", range: 15...19, color: "HeavyRed",
                     advice: "Your score suggests moderately severe depression. Please reach out to a mental health professional or use the crisis resources in this app as soon as possible."),
                    (label: "Severe Depression", range: 20...27, color: "HeavyRed",
                     advice: "Your score suggests severe depression. Please seek immediate professional support. Contact Safe Call Now (1-206-459-3020) or a trusted supervisor today."),
                ],
                footnote: "This tool is for informational purposes only and is not a clinical diagnosis. If you are in crisis, call 988 (Suicide & Crisis Lifeline) or Safe Call Now at 1-206-459-3020."
            )
        ),
        SelfAssessment(
            title: "PCL-5",
            subtitle: "PTSD Checklist – DSM-5",
            icon: "bolt.shield.fill",
            color: "HeavyRed",
            description: "The PCL-5 is a 20-item validated screening tool for PTSD symptoms over the past month. Commonly used in first responder populations.",
            questions: [
                AssessmentQuestion(text: "Repeated, disturbing, unwanted memories of a stressful experience?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Repeated, disturbing dreams of a stressful experience?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Suddenly feeling or acting as if the experience were actually happening again (as if you were actually back there reliving it)?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Feeling very upset when something reminded you of the experience?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Having strong physical reactions when reminded (heart pounding, trouble breathing, sweating)?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Avoiding memories, thoughts, or feelings related to the experience?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Avoiding external reminders (people, places, activities, situations)?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Trouble remembering important parts of the stressful experience?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Having strong negative beliefs about yourself, others, or the world?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Blaming yourself or others for the stressful experience or its aftermath?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Having strong negative feelings such as fear, horror, anger, guilt, or shame?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Loss of interest in activities you used to enjoy?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Feeling distant or cut off from other people?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Trouble experiencing positive feelings?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Irritable behavior, angry outbursts, or acting aggressively?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Taking too many risks or doing things that could cause you harm?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Being 'super-alert' or watchful or on guard?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Feeling jumpy or easily startled?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Having difficulty concentrating?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
                AssessmentQuestion(text: "Trouble falling or staying asleep?",
                    options: ["Not at all (0)", "A little bit (1)", "Moderately (2)", "Quite a bit (3)", "Extremely (4)"]),
            ],
            scoring: ScoringGuide(
                ranges: [
                    (label: "Below Clinical Threshold", range: 0...31, color: "PositiveGreen",
                     advice: "Your score is below the clinical threshold for PTSD. Continue monitoring your wellbeing and use the resources in this app to maintain your mental health."),
                    (label: "Probable PTSD – Moderate", range: 32...49, color: "WarningAmber",
                     advice: "Your score suggests probable PTSD at a moderate level. Speaking with a trauma-informed therapist is strongly recommended. EMDR and CPT are effective treatments."),
                    (label: "Probable PTSD – Severe", range: 50...80, color: "HeavyRed",
                     advice: "Your score indicates significant PTSD symptoms. Please reach out to a mental health professional as soon as possible. Safe Call Now (1-206-459-3020) is available 24/7."),
                ],
                footnote: "A score of 33 or higher is often used as a cutpoint for probable PTSD. This is a screening tool, not a diagnosis. Please consult a licensed clinician."
            )
        ),
        SelfAssessment(
            title: "Maslach Burnout",
            subtitle: "Occupational Burnout Inventory (Adapted)",
            icon: "flame.fill",
            color: "WarningAmber",
            description: "This adapted burnout inventory measures exhaustion, depersonalization, and sense of accomplishment. Designed for first responders.",
            questions: [
                AssessmentQuestion(text: "I feel emotionally drained from my work.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I feel used up at the end of the workday.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I feel fatigued when I get up in the morning and face another day on the job.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I have become more callous toward people since I took this job.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I worry that this job is hardening me emotionally.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I don't really care what happens to some of the people I help.",
                    options: ["Never (0)", "A few times a year (1)", "Monthly (2)", "A few times a week (3)", "Every day (4)"]),
                AssessmentQuestion(text: "I feel I'm positively influencing other people's lives through my work.",
                    options: ["Every day (4)", "A few times a week (3)", "Monthly (2)", "A few times a year (1)", "Never (0)"]),
                AssessmentQuestion(text: "I feel very energetic at work.",
                    options: ["Every day (4)", "A few times a week (3)", "Monthly (2)", "A few times a year (1)", "Never (0)"]),
                AssessmentQuestion(text: "I can easily create a relaxed atmosphere with the people I work with.",
                    options: ["Every day (4)", "A few times a week (3)", "Monthly (2)", "A few times a year (1)", "Never (0)"]),
            ],
            scoring: ScoringGuide(
                ranges: [
                    (label: "Low Burnout Risk", range: 0...12, color: "PositiveGreen",
                     advice: "Your score suggests a low risk of burnout. You appear to be managing occupational stress well. Continue your self-care practices and check in regularly."),
                    (label: "Moderate Burnout Risk", range: 13...24, color: "WarningAmber",
                     advice: "Your score suggests moderate burnout. Consider discussing workload, rest, and coping strategies with a peer supporter or counselor. Small changes matter."),
                    (label: "High Burnout Risk", range: 25...36, color: "HeavyRed",
                     advice: "Your score indicates high burnout risk. Please speak with a mental health professional or supervisor. Taking time to recover now is critical for long-term health."),
                ],
                footnote: "This is an adapted screening tool, not the full validated Maslach Burnout Inventory. Results are private and stored only on your device."
            )
        ),
        SelfAssessment(
            title: "GAD-7",
            subtitle: "Generalized Anxiety Disorder Screener",
            icon: "waveform.path.ecg",
            color: "AccentTeal",
            description: "The GAD-7 is a 7-question validated screening tool for generalized anxiety disorder. Takes about 1 minute to complete.",
            questions: [
                AssessmentQuestion(text: "Feeling nervous, anxious, or on edge?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Not being able to stop or control worrying?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Worrying too much about different things?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Trouble relaxing?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Being so restless that it's hard to sit still?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Becoming easily annoyed or irritable?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
                AssessmentQuestion(text: "Feeling afraid, as if something awful might happen?",
                    options: ["Not at all (0)", "Several days (1)", "More than half the days (2)", "Nearly every day (3)"]),
            ],
            scoring: ScoringGuide(
                ranges: [
                    (label: "Minimal Anxiety", range: 0...4, color: "PositiveGreen",
                     advice: "Your score suggests minimal anxiety. Keep monitoring your stress levels and use the breathing techniques in this app when you feel pressure building."),
                    (label: "Mild Anxiety", range: 5...9, color: "WarningAmber",
                     advice: "Your score suggests mild anxiety. Practicing box breathing, grounding exercises, and regular physical activity can significantly help at this level."),
                    (label: "Moderate Anxiety", range: 10...14, color: "WarningAmber",
                     advice: "Your score suggests moderate anxiety. Consider speaking with a counselor or peer supporter. Cognitive behavioral strategies are highly effective."),
                    (label: "Severe Anxiety", range: 15...21, color: "HeavyRed",
                     advice: "Your score suggests severe anxiety. Please speak with a mental health professional. If you are in acute distress, contact Safe Call Now at 1-206-459-3020."),
                ],
                footnote: "The GAD-7 is a screening tool, not a diagnostic instrument. Results are private and stored only on this device. Consult a clinician for evaluation."
            )
        ),
    ]
}
