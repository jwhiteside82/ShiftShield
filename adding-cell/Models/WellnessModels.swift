import Foundation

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
    ]
}
