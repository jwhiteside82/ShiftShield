import SwiftUI

// MARK: - Handoff Priority

enum HandoffPriority: String, CaseIterable, Identifiable, Codable {
    case critical, urgent, normal
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var icon: String {
        switch self {
        case .critical: return "exclamationmark.triangle.fill"
        case .urgent:   return "exclamationmark.circle.fill"
        case .normal:   return "info.circle.fill"
        }
    }
    var color: Color {
        switch self {
        case .critical: return AppColors.heavyRed
        case .urgent:   return AppColors.warningAmber
        case .normal:   return AppColors.positiveGreen
        }
    }
}

// MARK: - Handoff Entry

struct HandoffEntry: Identifiable, Codable {
    var id: UUID = UUID()
    let title: String
    let body: String
    let priority: HandoffPriority
    let tag: String?
    let date: Date
    var pushedToOncoming: Bool = false
}

// MARK: - Sample Data

enum HandoffSampleData {
    static let entries: [HandoffEntry] = [
        HandoffEntry(
            title: "Stretcher Hydraulic – Left Side Weak",
            body: "Unit 7 stretcher left-side hydraulic is slow to lock. Use manual override for now. Maintenance ticket #4412.",
            priority: .urgent, tag: "Equipment",
            date: Date().addingTimeInterval(-3600)
        ),
        HandoffEntry(
            title: "Frequent Caller – 4th & Maple",
            body: "Patient John D., 67, has called 3 times this week. Known COPD. Social work referral in CAD.",
            priority: .normal, tag: "Patient",
            date: Date().addingTimeInterval(-7200)
        ),
        HandoffEntry(
            title: "Construction Zone – River Rd",
            body: "Bridge construction causes ~4 min delay northbound. Use Oak Ave alternate for District 2 calls.",
            priority: .normal, tag: "Scene",
            date: Date().addingTimeInterval(-10800)
        ),
    ]
}
