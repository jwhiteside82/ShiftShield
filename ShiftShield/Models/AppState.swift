import SwiftUI
import Combine
import CoreLocation

// MARK: - Shared App State (persisted locally)

class AppState: ObservableObject {
    static let shared = AppState()

    // Role selections (persisted via @AppStorage in OnboardingView, mirrored here for access)
    @Published var agencyType: String = UserDefaults.standard.string(forKey: "onboardingAgencyType") ?? ""
    @Published var specificRole: String = UserDefaults.standard.string(forKey: "onboardingRole") ?? ""

    // Employee age for fatigue/readiness calibration
    @Published var employeeAge: Int = UserDefaults.standard.object(forKey: "employee_age") as? Int ?? 32 {
        didSet { UserDefaults.standard.set(employeeAge, forKey: "employee_age") }
    }

    // Sleep interruptions for 36-hr shift prompt
    @Published var sleepInterruptions: Int = UserDefaults.standard.object(forKey: "sleep_interruptions") as? Int ?? 0 {
        didSet { UserDefaults.standard.set(sleepInterruptions, forKey: "sleep_interruptions") }
    }

    @Published var checkIns: [WellnessCheckIn] = [] {
        didSet { save() }
    }
    @Published var readinessEntries: [ReadinessEntry] = [] {
        didSet { saveReadiness() }
    }
    @Published var imsafeEntries: [IMSAFEEntry] = [] {
        didSet { saveIMSAFE() }
    }
    @Published var moodEntries: [MoodEntry] = [] {
        didSet { saveMood() }
    }
    @Published var postCallCheckIns: [PostCallCheckIn] = [] {
        didSet { savePostCall() }
    }
    @Published var mealLogs: [MealLog] = [] {
        didSet { saveMealLogs() }
    }
    @Published var watchHandoffEntries: [WatchHandoffEntry] = [] {
        didSet { saveWatchHandoffs() }
    }
    @Published var stressEntries: [StressEntry] = [] {
        didSet { saveStress() }
    }
    @Published var checkOnMeAlerts: [CheckOnMeAlert] = [] {
        didSet { saveCheckOnMe() }
    }
    @Published var napEntries: [NapEntry] = [] {
        didSet { saveNaps() }
    }
    @Published var handoffNotes: [HandoffEntry] = [] {
        didSet { saveHandoffs() }
    }

    private let handoffNotesKey = "handoff_notes"

    // Pending sleep import from HealthKit (consumed by ReadinessLogSheet on appear)
    var pendingSleepImport: NightlySleepSummary?

    // Supervisor readiness alert threshold (pushes supervisor notification when readiness drops below this)
    @Published var supervisorAlertThreshold: Int = UserDefaults.standard.object(forKey: "supervisor_alert_threshold") as? Int ?? 60 {
        didSet { UserDefaults.standard.set(supervisorAlertThreshold, forKey: "supervisor_alert_threshold") }
    }

    private let checkInsKey       = "wellness_checkins"
    private let readinessKey      = "readiness_entries"
    private let imsafeKey         = "imsafe_entries"
    private let moodKey           = "mood_entries"
    private let postCallKey       = "post_call_checkins"
    private let mealLogsKey       = "meal_logs"
    private let watchHandoffsKey  = "watch_handoff_entries"
    private let stressKey         = "stress_entries"
    private let checkOnMeKey      = "check_on_me_alerts"
    private let napKey            = "nap_entries"

    init() {
        loadCheckIns()
        loadReadiness()
        loadIMSAFE()
        loadMood()
        loadPostCall()
        loadMealLogs()
        loadWatchHandoffs()
        loadStress()
        loadCheckOnMe()
        loadNaps()
        loadHandoffs()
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
        evaluateSupervisorAlert()
        PhoneConnectivityManager.shared.pushContext()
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

    // MARK: IMSAFE

    func addIMSAFE(_ entry: IMSAFEEntry) {
        imsafeEntries.insert(entry, at: 0)
    }

    private func saveIMSAFE() {
        if let data = try? JSONEncoder().encode(imsafeEntries) {
            UserDefaults.standard.set(data, forKey: imsafeKey)
        }
    }

    private func loadIMSAFE() {
        guard let data = UserDefaults.standard.data(forKey: imsafeKey),
              let decoded = try? JSONDecoder().decode([IMSAFEEntry].self, from: data) else {
            imsafeEntries = []
            return
        }
        imsafeEntries = decoded
    }

    // MARK: Mood

    func addMood(_ entry: MoodEntry) {
        moodEntries.insert(entry, at: 0)
    }

    private func saveMood() {
        if let data = try? JSONEncoder().encode(moodEntries) {
            UserDefaults.standard.set(data, forKey: moodKey)
        }
    }

    private func loadMood() {
        guard let data = UserDefaults.standard.data(forKey: moodKey),
              let decoded = try? JSONDecoder().decode([MoodEntry].self, from: data) else {
            moodEntries = []
            return
        }
        moodEntries = decoded
    }

    // MARK: Post-Call Check-Ins

    func addPostCallCheckIn(_ entry: PostCallCheckIn) {
        postCallCheckIns.insert(entry, at: 0)
        evaluateSupervisorAlert()
    }

    private func savePostCall() {
        if let data = try? JSONEncoder().encode(postCallCheckIns) {
            UserDefaults.standard.set(data, forKey: postCallKey)
        }
    }

    private func loadPostCall() {
        guard let data = UserDefaults.standard.data(forKey: postCallKey),
              let decoded = try? JSONDecoder().decode([PostCallCheckIn].self, from: data) else {
            postCallCheckIns = SampleData.postCallCheckIns
            return
        }
        postCallCheckIns = decoded
    }

    // MARK: Meal Logs

    func addMealLog(_ entry: MealLog) {
        mealLogs.insert(entry, at: 0)
        evaluateSupervisorAlert()
    }

    private func saveMealLogs() {
        if let data = try? JSONEncoder().encode(mealLogs) {
            UserDefaults.standard.set(data, forKey: mealLogsKey)
        }
    }

    private func loadMealLogs() {
        guard let data = UserDefaults.standard.data(forKey: mealLogsKey),
              let decoded = try? JSONDecoder().decode([MealLog].self, from: data) else {
            mealLogs = []
            return
        }
        mealLogs = decoded
    }

    // MARK: Watch Handoff Entries (from Apple Watch voice notes)

    func addHandoffEntry(_ entry: WatchHandoffEntry) {
        watchHandoffEntries.insert(entry, at: 0)
        PhoneConnectivityManager.shared.pushContext()
    }

    private func saveWatchHandoffs() {
        if let data = try? JSONEncoder().encode(watchHandoffEntries) {
            UserDefaults.standard.set(data, forKey: watchHandoffsKey)
        }
    }

    private func loadWatchHandoffs() {
        guard let data = UserDefaults.standard.data(forKey: watchHandoffsKey),
              let decoded = try? JSONDecoder().decode([WatchHandoffEntry].self, from: data) else {
            watchHandoffEntries = []
            return
        }
        watchHandoffEntries = decoded
    }

    // MARK: Stress Entries

    func addStress(_ entry: StressEntry) {
        stressEntries.insert(entry, at: 0)
        // Re-check readiness against supervisor threshold after stress is added
        evaluateSupervisorAlert()
    }

    private func saveStress() {
        if let data = try? JSONEncoder().encode(stressEntries) {
            UserDefaults.standard.set(data, forKey: stressKey)
        }
    }

    private func loadStress() {
        guard let data = UserDefaults.standard.data(forKey: stressKey),
              let decoded = try? JSONDecoder().decode([StressEntry].self, from: data) else {
            stressEntries = SampleData.stressEntries
            return
        }
        stressEntries = decoded
    }

    // MARK: Check-On-Me Alerts

    func sendCheckOnMe(reason: CheckOnMeReason, note: String?) {
        let alert = CheckOnMeAlert(reason: reason, note: note)
        checkOnMeAlerts.insert(alert, at: 0)
        NotificationManager.shared.sendCheckOnMeAlert(reason: reason, note: note)
    }

    func acknowledgeCheckOnMe(_ id: UUID) {
        if let idx = checkOnMeAlerts.firstIndex(where: { $0.id == id }) {
            checkOnMeAlerts[idx].acknowledged = true
        }
    }

    private func saveCheckOnMe() {
        if let data = try? JSONEncoder().encode(checkOnMeAlerts) {
            UserDefaults.standard.set(data, forKey: checkOnMeKey)
        }
    }

    private func loadCheckOnMe() {
        guard let data = UserDefaults.standard.data(forKey: checkOnMeKey),
              let decoded = try? JSONDecoder().decode([CheckOnMeAlert].self, from: data) else {
            checkOnMeAlerts = []
            return
        }
        checkOnMeAlerts = decoded
    }

    // MARK: Nap Entries

    func addNap(_ entry: NapEntry) {
        napEntries.insert(entry, at: 0)
        evaluateSupervisorAlert()
    }

    private func saveNaps() {
        if let data = try? JSONEncoder().encode(napEntries) {
            UserDefaults.standard.set(data, forKey: napKey)
        }
    }

    private func loadNaps() {
        guard let data = UserDefaults.standard.data(forKey: napKey),
              let decoded = try? JSONDecoder().decode([NapEntry].self, from: data) else {
            napEntries = []
            return
        }
        napEntries = decoded
    }

    // MARK: Handoff Notes

    func addHandoffNote(_ entry: HandoffEntry) {
        handoffNotes.insert(entry, at: 0)
        // Mark as pushed to oncoming crew by persisting it
        NSLog("[AppState] Handoff note saved and pushed to oncoming crew: \(entry.title)")
    }

    private func saveHandoffs() {
        if let data = try? JSONEncoder().encode(handoffNotes) {
            UserDefaults.standard.set(data, forKey: handoffNotesKey)
        }
    }

    private func loadHandoffs() {
        guard let data = UserDefaults.standard.data(forKey: handoffNotesKey),
              let decoded = try? JSONDecoder().decode([HandoffEntry].self, from: data) else {
            handoffNotes = HandoffSampleData.entries
            return
        }
        handoffNotes = decoded
    }

    // MARK: Supervisor Threshold

    private var hasAlertedSupervisorToday = false
    private var lastAlertDate: Date? = nil

    func evaluateSupervisorAlert() {
        let score = adjustedReadinessScore
        let calendar = Calendar.current
        if let last = lastAlertDate, calendar.isDateInToday(last) {
            hasAlertedSupervisorToday = true
        } else {
            hasAlertedSupervisorToday = false
        }
        if score < supervisorAlertThreshold && !hasAlertedSupervisorToday {
            NotificationManager.shared.sendSupervisorThresholdAlert(
                score: score,
                threshold: supervisorAlertThreshold
            )
            lastAlertDate = .now
            hasAlertedSupervisorToday = true
        }
    }

    // MARK: Computed

    var latestReadiness: ReadinessEntry? { readinessEntries.first }

    /// Total readiness penalty from today's post-call check-ins, meals, PCR time, field time, and stress (capped at 50)
    var shiftReadinessPenalty: Int {
        let calendar = Calendar.current
        let todayCheckIns = postCallCheckIns.filter { calendar.isDateInToday($0.date) }
        let callTotal = todayCheckIns.reduce(0) { $0 + $1.readinessPenalty }
        let mealTotal = mealLogs.filter { calendar.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.readinessPenalty }
        let locationPenalty = LocationManager.shared.fieldTimePenalty
        let stressPenalty = latestStressPenalty
        let extraPenalty = ShiftConfig.shared.todayExtraPenalty
        let interruptPenalty = min(20, sleepInterruptions * 4) // 4 pts per interruption, max 20
        return min(60, callTotal + mealTotal + locationPenalty + stressPenalty + extraPenalty + interruptPenalty)
    }

    /// Age-based readiness modifier: older responders get additional fatigue weighting
    var ageFatigueModifier: Int {
        switch employeeAge {
        case ..<30: return 0
        case 30..<45: return 0
        case 45..<55: return -3
        case 55..<60: return -6
        default: return -10
        }
    }

    /// Breakdown of penalty contributors for display
    var penaltyBreakdown: (calls: Int, meals: Int, pcr: Int, fieldTime: Int, stress: Int) {
        let calendar = Calendar.current
        let todayCheckIns = postCallCheckIns.filter { calendar.isDateInToday($0.date) }
        let callOnly = todayCheckIns.reduce(0) { total, entry in
            let base = (entry.stressImpact + entry.emotionalLoad - 2)
            let mult: Double = entry.callType.isHighStress ? 1.4 : 1.0
            return total + min(20, Int(Double(base) * mult * 2.5))
        }
        let pcrOnly = todayCheckIns.reduce(0) { $0 + $1.pcrPenalty }
        let mealTotal = mealLogs.filter { calendar.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.readinessPenalty }
        let locationPenalty = LocationManager.shared.fieldTimePenalty
        return (callOnly, mealTotal, pcrOnly, locationPenalty, latestStressPenalty)
    }

    /// Most recent stress penalty from today (or most recent entry overall if none today)
    var latestStressPenalty: Int {
        let calendar = Calendar.current
        if let today = stressEntries.first(where: { calendar.isDateInToday($0.date) }) {
            return today.readinessPenalty
        }
        return 0
    }

    var latestStressEntry: StressEntry? {
        let calendar = Calendar.current
        return stressEntries.first(where: { calendar.isDateInToday($0.date) }) ?? stressEntries.first
    }

    /// Baseline readiness score adjusted by today's call + nutrition + location load + nap bonus + age modifier
    var adjustedReadinessScore: Int {
        let base = latestReadiness?.readinessScore ?? 70
        return max(0, min(100, base - shiftReadinessPenalty + todayNapBonus + ageFatigueModifier))
    }

    /// Sum of readiness bonuses from naps taken today
    var todayNapBonus: Int {
        let calendar = Calendar.current
        return napEntries
            .filter { calendar.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.readinessBonus }
    }

    /// Most recent nap entry today if any
    var latestNapToday: NapEntry? {
        napEntries.first { Calendar.current.isDateInToday($0.date) }
    }

    var todayMissedMealCount: Int {
        mealLogs.filter { Calendar.current.isDateInToday($0.date) && $0.status.isMissed }.count
    }

    // MARK: - Data Clearing

    /// Clear data for specific types within a CutoffMode window
    func clearData(before cutoff: CutoffMode, types: Set<DataType>) {
        if types.contains(.readiness) {
            readinessEntries = readinessEntries.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.mood) {
            moodEntries = moodEntries.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.checkIns) {
            checkIns = checkIns.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.postCall) {
            postCallCheckIns = postCallCheckIns.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.stress) {
            stressEntries = stressEntries.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.meals) {
            mealLogs = mealLogs.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.naps) {
            napEntries = napEntries.filter { !matches(cutoff, date: $0.date) }
        }
        if types.contains(.imsafe) {
            imsafeEntries = imsafeEntries.filter { !matches(cutoff, date: $0.date) }
        }
    }

    /// Wipe every tracked collection
    func clearAllData() {
        checkIns = []
        readinessEntries = []
        imsafeEntries = []
        moodEntries = []
        postCallCheckIns = []
        mealLogs = []
        watchHandoffEntries = []
        stressEntries = []
        checkOnMeAlerts = []
        napEntries = []
        handoffNotes = []
    }

    private func matches(_ mode: CutoffMode, date: Date) -> Bool {
        switch mode {
        case .newer(let cutoff): return date >= cutoff
        case .older(let cutoff): return date < cutoff
        }
    }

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
