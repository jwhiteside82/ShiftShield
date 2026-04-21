import Foundation
import SwiftUI

// MARK: - Stress Source

enum StressSource: String, Codable, CaseIterable, Identifiable {
    case personal   = "Personal / Family"
    case financial  = "Financial"
    case relationship = "Relationship"
    case sleep      = "Sleep / Rest"
    case workload   = "Workload"
    case conflict   = "Workplace Conflict"
    case health     = "Health"
    case other      = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .personal:     return "house.fill"
        case .financial:    return "dollarsign.circle.fill"
        case .relationship: return "heart.fill"
        case .sleep:        return "bed.double.fill"
        case .workload:     return "tray.full.fill"
        case .conflict:     return "person.2.slash.fill"
        case .health:       return "cross.case.fill"
        case .other:        return "ellipsis.circle.fill"
        }
    }
}

// MARK: - Stress Entry

struct StressEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let level: Int          // 1 (calm) – 5 (overwhelmed)
    let sources: [StressSource]
    let notes: String?

    init(id: UUID = UUID(), date: Date = .now,
         level: Int, sources: [StressSource], notes: String? = nil) {
        self.id = id; self.date = date
        self.level = level
        self.sources = sources
        self.notes = notes
    }

    /// Penalty applied to readiness. Level 1 = 0 pts, Level 5 = 12 pts.
    var readinessPenalty: Int {
        switch level {
        case 1: return 0
        case 2: return 2
        case 3: return 5
        case 4: return 8
        case 5: return 12
        default: return 0
        }
    }

    var levelLabel: String {
        ["", "Calm", "Low", "Moderate", "High", "Overwhelmed"][max(0, min(5, level))]
    }

    var levelColor: Color {
        switch level {
        case 1: return AppColors.positiveGreen
        case 2: return AppColors.accent
        case 3: return AppColors.warningAmber
        case 4: return Color.orange
        default: return AppColors.heavyRed
        }
    }
}

// MARK: - Check-On-Me Alert

enum CheckOnMeReason: String, Codable, CaseIterable, Identifiable {
    case badCall        = "Bad Call"
    case overwhelmed    = "Feeling Overwhelmed"
    case personal       = "Personal Crisis"
    case injury         = "Possible Injury"
    case conflict       = "Crew Conflict"
    case other          = "Other — Just Talk"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .badCall:     return "staroflife.fill"
        case .overwhelmed: return "exclamationmark.triangle.fill"
        case .personal:    return "heart.slash.fill"
        case .injury:      return "bandage.fill"
        case .conflict:    return "person.2.slash.fill"
        case .other:       return "bubble.left.and.bubble.right.fill"
        }
    }

    var color: Color {
        switch self {
        case .badCall, .personal, .injury: return AppColors.heavyRed
        case .overwhelmed, .conflict:      return AppColors.warningAmber
        case .other:                       return AppColors.accent
        }
    }
}

struct CheckOnMeAlert: Identifiable, Codable {
    let id: UUID
    let date: Date
    let reason: CheckOnMeReason
    let note: String?
    var acknowledged: Bool

    init(id: UUID = UUID(), date: Date = .now, reason: CheckOnMeReason,
         note: String? = nil, acknowledged: Bool = false) {
        self.id = id; self.date = date
        self.reason = reason
        self.note = note
        self.acknowledged = acknowledged
    }
}

// MARK: - Sample Data

extension SampleData {
    static let stressEntries: [StressEntry] = [
        StressEntry(date: .now, level: 2, sources: [.workload]),
        StressEntry(date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!,
                    level: 3, sources: [.sleep, .personal]),
        StressEntry(date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!,
                    level: 4, sources: [.financial, .workload], notes: "Long stretch of tough calls."),
    ]
}
