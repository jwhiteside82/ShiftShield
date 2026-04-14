import Foundation
import SwiftUI

// MARK: - Call Type

enum CallType: String, CaseIterable, Codable, Identifiable {
    case medicalRoutine   = "Medical – Routine"
    case medicalTrauma    = "Medical – Trauma"
    case pediatric        = "Pediatric"
    case cardiac          = "Cardiac Arrest"
    case mci              = "MCI / Mass Casualty"
    case mentalHealth     = "Mental Health / Psych"
    case violentScene     = "Violent Scene"
    case mva              = "Motor Vehicle Accident"
    case other            = "Other"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .medicalRoutine:  return "cross.case.fill"
        case .medicalTrauma:   return "staroflife.fill"
        case .pediatric:       return "figure.child"
        case .cardiac:         return "heart.fill"
        case .mci:             return "exclamationmark.triangle.fill"
        case .mentalHealth:    return "brain.head.profile"
        case .violentScene:    return "shield.fill"
        case .mva:             return "car.side.fill"
        case .other:           return "list.bullet.clipboard.fill"
        }
    }

    var isHighStress: Bool {
        switch self {
        case .pediatric, .cardiac, .mci, .violentScene: return true
        default: return false
        }
    }
}

// MARK: - Post-Call Check-In Entry

struct PostCallCheckIn: Identifiable, Codable {
    let id: UUID
    let date: Date
    let callType: CallType
    let stressImpact: Int      // 1 (none) – 5 (significant)
    let emotionalLoad: Int     // 1 (light) – 5 (very heavy)
    let needsSupport: Bool
    let note: String?
    /// Minutes taken to complete the Patient Care Report/Chart (nil = not logged)
    let pcrMinutes: Int?

    init(id: UUID = UUID(), date: Date = .now,
         callType: CallType, stressImpact: Int, emotionalLoad: Int,
         needsSupport: Bool = false, note: String? = nil,
         pcrMinutes: Int? = nil) {
        self.id = id
        self.date = date
        self.callType = callType
        self.stressImpact = stressImpact
        self.emotionalLoad = emotionalLoad
        self.needsSupport = needsSupport
        self.note = note
        self.pcrMinutes = pcrMinutes
    }

    // MARK: PCR time penalty (0–8 pts)
    // Normal PCR ~ ≤20 min. Extended time suggests fatigue / cognitive load.
    var pcrPenalty: Int {
        guard let mins = pcrMinutes else { return 0 }
        switch mins {
        case ..<21:  return 0
        case 21..<35: return 2
        case 35..<60: return 4
        case 60..<90: return 6
        default:      return 8
        }
    }

    var pcrPerformanceLabel: String? {
        guard let mins = pcrMinutes else { return nil }
        switch mins {
        case ..<21:   return "Efficient"
        case 21..<35: return "Normal"
        case 35..<60: return "Elevated"
        default:      return "High Load"
        }
    }

    /// Readiness penalty contributed by this check-in (0–25 pts reduction)
    var readinessPenalty: Int {
        let base = (stressImpact + emotionalLoad - 2) // 0-8 range
        let multiplier: Double = callType.isHighStress ? 1.4 : 1.0
        let callPenalty = min(20, Int(Double(base) * multiplier * 2.5))
        return min(25, callPenalty + pcrPenalty)
    }

    var severityLabel: String {
        let avg = Double(stressImpact + emotionalLoad) / 2.0
        switch avg {
        case ..<2: return "Low Impact"
        case 2..<3.5: return "Moderate"
        default: return "High Impact"
        }
    }

    var severityColor: String {
        let avg = Double(stressImpact + emotionalLoad) / 2.0
        switch avg {
        case ..<2: return "PositiveGreen"
        case 2..<3.5: return "WarningAmber"
        default: return "HeavyRed"
        }
    }
}

// MARK: - Meal Log

enum MealType: String, CaseIterable, Codable, Identifiable {
    case breakfast  = "Breakfast"
    case lunch      = "Lunch"
    case dinner     = "Dinner"
    case snack      = "Snack"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch:     return "sun.max.fill"
        case .dinner:    return "moon.stars.fill"
        case .snack:     return "carrot.fill"
        }
    }
}

enum MealStatus: String, CaseIterable, Codable, Identifiable {
    case eaten       = "Ate"
    case skipped     = "Skipped – No Time"
    case partialOnly = "Partial – Interrupted"
    case delayed     = "Significantly Delayed"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .eaten:       return "checkmark.circle.fill"
        case .skipped:     return "xmark.circle.fill"
        case .partialOnly: return "minus.circle.fill"
        case .delayed:     return "clock.badge.exclamationmark.fill"
        }
    }

    var color: String {
        switch self {
        case .eaten:       return "PositiveGreen"
        case .skipped:     return "HeavyRed"
        case .partialOnly: return "WarningAmber"
        case .delayed:     return "WarningAmber"
        }
    }

    /// Readiness penalty for this meal status (0–8 pts)
    var readinessPenalty: Int {
        switch self {
        case .eaten:       return 0
        case .partialOnly: return 2
        case .delayed:     return 4
        case .skipped:     return 7
        }
    }

    var isMissed: Bool { self != .eaten }
}

struct MealLog: Identifiable, Codable {
    let id: UUID
    let date: Date
    let mealType: MealType
    let status: MealStatus
    let hoursSinceLastMeal: Int?   // nil if unknown
    let note: String?

    init(id: UUID = UUID(), date: Date = .now,
         mealType: MealType, status: MealStatus,
         hoursSinceLastMeal: Int? = nil,
         note: String? = nil) {
        self.id = id
        self.date = date
        self.mealType = mealType
        self.status = status
        self.hoursSinceLastMeal = hoursSinceLastMeal
        self.note = note
    }

    var readinessPenalty: Int { status.readinessPenalty }
}

// MARK: - Sample Data

extension SampleData {
    static let postCallCheckIns: [PostCallCheckIn] = [
        PostCallCheckIn(
            date: Calendar.current.date(byAdding: .hour, value: -1, to: .now)!,
            callType: .cardiac, stressImpact: 4, emotionalLoad: 4,
            needsSupport: false, note: "Pediatric cardiac—patient didn't make it."
        ),
        PostCallCheckIn(
            date: Calendar.current.date(byAdding: .hour, value: -3, to: .now)!,
            callType: .mva, stressImpact: 2, emotionalLoad: 2
        ),
        PostCallCheckIn(
            date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!,
            callType: .mentalHealth, stressImpact: 3, emotionalLoad: 3,
            needsSupport: false, note: "Long scene, patient needed a lot of reassurance."
        ),
    ]
}
