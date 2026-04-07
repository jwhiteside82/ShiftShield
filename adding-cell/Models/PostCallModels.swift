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

    init(id: UUID = UUID(), date: Date = .now,
         callType: CallType, stressImpact: Int, emotionalLoad: Int,
         needsSupport: Bool = false, note: String? = nil) {
        self.id = id
        self.date = date
        self.callType = callType
        self.stressImpact = stressImpact
        self.emotionalLoad = emotionalLoad
        self.needsSupport = needsSupport
        self.note = note
    }

    /// Readiness penalty contributed by this check-in (0–20 pts reduction)
    var readinessPenalty: Int {
        let base = (stressImpact + emotionalLoad - 2) // 0-8 range
        let multiplier: Double = callType.isHighStress ? 1.4 : 1.0
        let raw = Double(base) * multiplier * 2.5
        return min(20, Int(raw))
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
