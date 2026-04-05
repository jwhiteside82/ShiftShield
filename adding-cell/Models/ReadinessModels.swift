import Foundation

// MARK: - Readiness Entry

struct ReadinessEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let sleepHours: Double
    let fatigueLevel: Int    // 1 (rested) – 5 (exhausted)
    let stressLevel: Int     // 1 (calm) – 5 (stressed)
    let hydration: Bool
    let priorInjury: Bool
    let notes: String?

    init(id: UUID = UUID(), date: Date = .now,
         sleepHours: Double, fatigueLevel: Int, stressLevel: Int,
         hydration: Bool = true, priorInjury: Bool = false, notes: String? = nil) {
        self.id = id; self.date = date
        self.sleepHours = sleepHours
        self.fatigueLevel = fatigueLevel
        self.stressLevel = stressLevel
        self.hydration = hydration
        self.priorInjury = priorInjury
        self.notes = notes
    }

    /// 0–100 readiness score
    var readinessScore: Int {
        let sleepScore = min(sleepHours / 8.0, 1.0) * 40
        let fatigueScore = Double(6 - fatigueLevel) / 5.0 * 30
        let stressScore = Double(6 - stressLevel) / 5.0 * 20
        let hydrBonus: Double = hydration ? 5 : 0
        let injuryPenalty: Double = priorInjury ? -5 : 0
        return max(0, min(100, Int(sleepScore + fatigueScore + stressScore + hydrBonus + injuryPenalty)))
    }

    var readinessLabel: String {
        switch readinessScore {
        case 80...100: return "Peak Ready"
        case 60..<80:  return "Good to Go"
        case 40..<60:  return "Monitor"
        default:       return "At Risk"
        }
    }
}

// MARK: - Pre-Shift Checklist Item

struct ChecklistItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    var isChecked: Bool = false
}

// MARK: - Readiness Sample Data

extension SampleData {
    static let readinessEntries: [ReadinessEntry] = [
        ReadinessEntry(date: .now, sleepHours: 7, fatigueLevel: 2, stressLevel: 2, hydration: true, priorInjury: false, notes: "Feeling solid today."),
        ReadinessEntry(date: Calendar.current.date(byAdding: .day, value: -1, to: .now)!, sleepHours: 5.5, fatigueLevel: 3, stressLevel: 3, hydration: true, priorInjury: false),
        ReadinessEntry(date: Calendar.current.date(byAdding: .day, value: -2, to: .now)!, sleepHours: 6, fatigueLevel: 3, stressLevel: 4, hydration: false, priorInjury: false),
        ReadinessEntry(date: Calendar.current.date(byAdding: .day, value: -3, to: .now)!, sleepHours: 8, fatigueLevel: 1, stressLevel: 1, hydration: true, priorInjury: false),
        ReadinessEntry(date: Calendar.current.date(byAdding: .day, value: -4, to: .now)!, sleepHours: 4, fatigueLevel: 5, stressLevel: 4, hydration: false, priorInjury: true),
    ]

    static let defaultChecklist: [ChecklistItem] = [
        ChecklistItem(title: "Inventory Check",              icon: "list.clipboard.fill"),
        ChecklistItem(title: "Vehicle Check",                icon: "car.side.fill"),
        ChecklistItem(title: "Face-To-Face Narcotics Check", icon: "cross.case.fill"),
        ChecklistItem(title: "Spare Truck(s) Check",         icon: "truck.box.fill"),
        ChecklistItem(title: "Daily Duties",                 icon: "checkmark.rectangle.fill"),
        ChecklistItem(title: "Proper Attire for Weather",    icon: "thermometer.medium"),
        ChecklistItem(title: "PPE Inspected",                icon: "shield.checkered"),
        ChecklistItem(title: "Radio Tested",                 icon: "radio"),
        ChecklistItem(title: "Hydrated & Fueled",            icon: "drop.fill"),
        ChecklistItem(title: "Briefed on Active Calls",      icon: "doc.text.fill"),
    ]
}
