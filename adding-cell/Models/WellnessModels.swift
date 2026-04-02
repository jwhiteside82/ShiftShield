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
    let color: String // name of AppColor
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

    static let resources: [WellnessResource] = [
        WellnessResource(icon: "wind", title: "Grounding Techniques", subtitle: "Quick exercises to reset after a tough shift", color: "AccentTeal"),
        WellnessResource(icon: "person.2.fill", title: "Peer Support", subtitle: "Connect with trained peer support members", color: "PositiveGreen"),
        WellnessResource(icon: "phone.arrow.up.right", title: "EAP Resources", subtitle: "Your agency's employee assistance program", color: "WarningAmber"),
        WellnessResource(icon: "heart.text.square", title: "Chaplain Services", subtitle: "Confidential spiritual & emotional care", color: "HeavyRed"),
    ]
}
