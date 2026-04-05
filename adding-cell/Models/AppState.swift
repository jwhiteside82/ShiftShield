import SwiftUI
import Combine

// MARK: - Shared App State (persisted locally)

class AppState: ObservableObject {
    static let shared = AppState()

    @Published var checkIns: [WellnessCheckIn] = [] {
        didSet { save() }
    }
    @Published var readinessEntries: [ReadinessEntry] = [] {
        didSet { saveReadiness() }
    }

    private let checkInsKey = "wellness_checkins"
    private let readinessKey = "readiness_entries"

    init() {
        loadCheckIns()
        loadReadiness()
    }

    // MARK: Check-Ins

    func addCheckIn(_ entry: WellnessCheckIn) {
        checkIns.insert(entry, at: 0)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(checkIns) {
            UserDefaults.standard.set(data, forKey: checkInsKey)
        }
    }

    private func loadCheckIns() {
        guard let data = UserDefaults.standard.data(forKey: checkInsKey),
              let decoded = try? JSONDecoder().decode([WellnessCheckIn].self, from: data) else {
            checkIns = SampleData.recentCheckIns
            return
        }
        checkIns = decoded
    }

    // MARK: Readiness

    func addReadiness(_ entry: ReadinessEntry) {
        readinessEntries.insert(entry, at: 0)
        if entry.readinessScore < 50 {
            NotificationManager.shared.sendLowReadinessAlert(score: entry.readinessScore)
        }
    }

    private func saveReadiness() {
        if let data = try? JSONEncoder().encode(readinessEntries) {
            UserDefaults.standard.set(data, forKey: readinessKey)
        }
    }

    private func loadReadiness() {
        guard let data = UserDefaults.standard.data(forKey: readinessKey),
              let decoded = try? JSONDecoder().decode([ReadinessEntry].self, from: data) else {
            readinessEntries = SampleData.readinessEntries
            return
        }
        readinessEntries = decoded
    }

    // MARK: Computed

    var latestReadiness: ReadinessEntry? { readinessEntries.first }

    var weeklyWellnessTrend: [TrendPoint] {
        let calendar = Calendar.current
        let today = Date()
        let days = (0..<7).reversed().map { offset -> TrendPoint in
            let date = calendar.date(byAdding: .day, value: -offset, to: today)!
            let label = calendar.shortWeekdaySymbols[calendar.component(.weekday, from: date) - 1]
            let dayEntries = checkIns.filter { calendar.isDate($0.date, inSameDayAs: date) }
            let score = dayEntries.isEmpty ? 0 : dayEntries.map(\.overallScore).reduce(0, +) / Double(dayEntries.count)
            return TrendPoint(day: label, score: score)
        }
        return days
    }
}
