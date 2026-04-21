import Foundation
import SwiftUI

// MARK: - Nap Entry

struct NapEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let durationMinutes: Int

    init(id: UUID = UUID(), date: Date = .now, durationMinutes: Int) {
        self.id = id
        self.date = date
        self.durationMinutes = durationMinutes
    }

    /// Readiness bonus: diminishing returns — max +12 pts for ideal power nap / full cycle
    var readinessBonus: Int {
        switch durationMinutes {
        case ..<10:   return 1   // micro-nap
        case 10..<20: return 4   // caffeine-nap window
        case 20..<30: return 7   // classic power nap
        case 30..<60: return 5   // early sleep cycle — can cause grogginess
        case 60..<90: return 4
        default:      return 10  // full 90-min cycle
        }
    }

    var durationLabel: String {
        if durationMinutes < 60 {
            return "\(durationMinutes) min"
        }
        let h = durationMinutes / 60
        let m = durationMinutes % 60
        return m == 0 ? "\(h) hr" : "\(h) hr \(m) min"
    }

    var qualityLabel: String {
        switch readinessBonus {
        case 7...: return "Power Nap ⚡"
        case 4..<7: return "Good Rest"
        case 2..<4: return "Light Rest"
        default:   return "Micro-Nap"
        }
    }

    var qualityColor: Color {
        switch readinessBonus {
        case 7...: return AppColors.positiveGreen
        case 4..<7: return AppColors.accent
        case 2..<4: return AppColors.warningAmber
        default:   return AppColors.subtleText
        }
    }
}

// MARK: - Sample Data

extension SampleData {
    static let napEntries: [NapEntry] = []
}
