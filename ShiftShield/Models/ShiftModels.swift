import SwiftUI

// MARK: - Shift Identifiers

enum ShiftIdentifier: String, CaseIterable, Identifiable, Codable {
    case a = "A"
    case b = "B"
    case c = "C"
    var id: String { rawValue }
    var label: String { "\(rawValue) Shift" }
    var color: Color {
        switch self {
        case .a: return Color(red: 0.90, green: 0.22, blue: 0.22) // Red
        case .b: return Color(red: 0.25, green: 0.45, blue: 0.95) // Blue
        case .c: return Color(red: 0.18, green: 0.72, blue: 0.35) // Green
        }
    }
}

// MARK: - Shift Schedule (9-day repeating pattern)
// Anchor: March 29, 2025
// B: Mar 29, Mar 31, Apr 2  (+9 each)
// A: Apr 1,  Apr 3,  Apr 5  (+9 each)
// C: Apr 4,  Apr 6,  Apr 8  (+9 each)
// 9-day pattern from anchor (Mar 29 = index 0):
//   0=B, 1=C, 2=B, 3=A, 4=B, 5=A, 6=C, 7=A, 8=C

enum BerkeleyShiftSchedule {
    private static let pattern: [ShiftIdentifier] = [.b,.c,.b,.a,.b,.a,.c,.a,.c]
    private static let anchor: Date = {
        var comps = DateComponents(); comps.year = 2025; comps.month = 3; comps.day = 29
        return Calendar.current.date(from: comps)!
    }()

    static func shift(for date: Date) -> ShiftIdentifier {
        let cal = Calendar.current
        let anchorDay = cal.startOfDay(for: anchor)
        let targetDay = cal.startOfDay(for: date)
        let diff = cal.dateComponents([.day], from: anchorDay, to: targetDay).day ?? 0
        let idx = ((diff % pattern.count) + pattern.count) % pattern.count
        return pattern[idx]
    }

    /// All dates in current month that belong to a given shift
    static func dates(for shift: ShiftIdentifier, in month: Date = .now) -> [Date] {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: month),
              let firstDay = cal.date(from: cal.dateComponents([.year, .month], from: month)) else { return [] }
        return range.compactMap { day -> Date? in
            guard let date = cal.date(byAdding: .day, value: day - 1, to: firstDay) else { return nil }
            return self.shift(for: date) == shift ? date : nil
        }
    }
}

// MARK: - Extra Shift

struct ExtraShift: Identifiable, Codable {
    let id: UUID
    let date: Date
    let hours: Double
    let note: String

    init(id: UUID = UUID(), date: Date, hours: Double = 12, note: String = "") {
        self.id = id; self.date = date; self.hours = hours; self.note = note
    }

    /// Readiness penalty for working an extra shift (0–20 pts based on length)
    var readinessPenalty: Int { Int(min(20, hours * 1.5)) }
}

// MARK: - Crew Roster

struct CrewRosterMember: Identifiable, Hashable, Codable {
    let id: UUID
    let lastName: String
    let license: String
    var displayName: String { lastName }
    var fullLabel: String { "\(lastName) — \(license)" }
    var initials: String {
        let parts = lastName.split(separator: " ")
        if parts.count > 1 {
            return parts.compactMap(\.first).map(String.init).joined()
        }
        return String(lastName.prefix(2)).uppercased()
    }
    var licenseColor: Color {
        if license.contains("Paramedic") { return Color(red: 0.85, green: 0.25, blue: 0.35) }
        if license.contains("AEMT")      { return Color(red: 1.00, green: 0.72, blue: 0.30) }
        return Color(red: 0.18, green: 0.83, blue: 0.75)
    }
    init(id: UUID = UUID(), lastName: String, license: String) {
        self.id = id
        self.lastName = lastName
        self.license = license
    }
}

// MARK: - Full Crew Roster (alphabetical)

enum CrewRoster {
    static let all: [CrewRosterMember] = rawRoster
        .sorted { $0.lastName.localizedCompare($1.lastName) == .orderedAscending }

    private static let rawRoster: [CrewRosterMember] = [
        .init(lastName: "Ash",          license: "EMT/Logistics Coordinator"),
        .init(lastName: "Barker",       license: "FTO/Paramedic"),
        .init(lastName: "Bratton",      license: "EMT"),
        .init(lastName: "Burton",       license: "Captain/Paramedic"),
        .init(lastName: "Bylan",        license: "Paramedic"),
        .init(lastName: "Chesney",      license: "EMT"),
        .init(lastName: "Christner",    license: "Lieutenant/Paramedic"),
        .init(lastName: "Coker",        license: "Paramedic"),
        .init(lastName: "Corby",        license: "EMT"),
        .init(lastName: "Cota",         license: "EMT"),
        .init(lastName: "J. Cox",       license: "EMT"),
        .init(lastName: "Q. Cox",       license: "FTO/Paramedic"),
        .init(lastName: "Daniels",      license: "FTO/Paramedic"),
        .init(lastName: "D. Rhodes",    license: "EMT"),
        .init(lastName: "Engraf",       license: "Lieutenant/Paramedic/RN"),
        .init(lastName: "Estep",        license: "Paramedic"),
        .init(lastName: "Ferguson",     license: "EMT"),
        .init(lastName: "Forrest",      license: "EMT"),
        .init(lastName: "Fox",          license: "AEMT"),
        .init(lastName: "Funk",         license: "Captain/Community Outreach/Paramedic"),
        .init(lastName: "Haislett",     license: "EMT"),
        .init(lastName: "Hankins",      license: "AEMT"),
        .init(lastName: "Hensley",      license: "AEMT"),
        .init(lastName: "Knight",       license: "EMT"),
        .init(lastName: "Lamm",         license: "Paramedic"),
        .init(lastName: "Larraga",      license: "Paramedic"),
        .init(lastName: "L. Rhoads",    license: "EMT"),
        .init(lastName: "Marler",       license: "Paramedic"),
        .init(lastName: "Mathiowetz",   license: "Lieutenant/Paramedic"),
        .init(lastName: "McConnell",    license: "Paramedic"),
        .init(lastName: "McIntosh",     license: "Training Lieutenant/Paramedic"),
        .init(lastName: "Megredy",      license: "EMT"),
        .init(lastName: "Miller",       license: "AEMT"),
        .init(lastName: "Neises",       license: "FTO/Paramedic"),
        .init(lastName: "Neufeld",      license: "Captain/Paramedic"),
        .init(lastName: "Rea",          license: "EMT"),
        .init(lastName: "Reeves",       license: "EMT"),
        .init(lastName: "Russell",      license: "AEMT"),
        .init(lastName: "Schroeder",    license: "FTO/AEMT"),
        .init(lastName: "Seiwert",      license: "AEMT"),
        .init(lastName: "Shields",      license: "Paramedic"),
        .init(lastName: "Smith",        license: "Paramedic"),
        .init(lastName: "Snyder",       license: "EMT"),
        .init(lastName: "Steinle",      license: "FTO/Paramedic"),
        .init(lastName: "Stinil",       license: "EMT"),
        .init(lastName: "Strobbe",      license: "AEMT"),
        .init(lastName: "Stueven",      license: "Deputy Chief/Paramedic"),
        .init(lastName: "Sturchio",     license: "Captain/Education Director/Paramedic"),
        .init(lastName: "Sullivan",     license: "FTO/AEMT"),
        .init(lastName: "Troughton",    license: "Paramedic"),
        .init(lastName: "Turnbull",     license: "Paramedic"),
        .init(lastName: "Turner",       license: "FTO/Paramedic"),
        .init(lastName: "Unruh",        license: "FTO/Paramedic"),
        .init(lastName: "Upchurch",     license: "EMT"),
        .init(lastName: "Whiteside",    license: "Paramedic"),
        .init(lastName: "Williams",     license: "Chief/Paramedic/RN"),
        .init(lastName: "Woodruff",     license: "Paramedic"),
    ]
}

// MARK: - Shift Configuration (persisted)

class ShiftConfig: ObservableObject {
    static let shared = ShiftConfig()
    private let key = "shift_config"
    private let extraShiftsKey = "extra_shifts"

    /// The employee's assigned shift (A/B/C)
    @Published var myShift: ShiftIdentifier = .a {
        didSet { save() }
    }
    /// The shift currently active for the displayed handoff context
    @Published var shift: ShiftIdentifier = .a {
        didSet { save() }
    }
    @Published var truckNumber: String = "" {
        didSet { save() }
    }
    @Published var selectedCrewIds: [UUID] = [] {
        didSet { save() }
    }
    @Published var extraShifts: [ExtraShift] = [] {
        didSet { saveExtra() }
    }

    var selectedCrew: [CrewRosterMember] {
        selectedCrewIds.compactMap { id in CrewRoster.all.first { $0.id == id } }
    }

    /// All scheduled shift dates for this month (from Berkeley pattern)
    var myShiftDates: [Date] { BerkeleyShiftSchedule.dates(for: myShift) }

    /// Extra shift penalty for today's extra shifts
    var todayExtraPenalty: Int {
        let cal = Calendar.current
        return extraShifts.filter { cal.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.readinessPenalty }
    }

    /// Whether today is a scheduled 36-hour shift (3 or more consecutive scheduled shift days)
    var isTodayLongShift: Bool {
        extraShifts.first { Calendar.current.isDateInToday($0.date) && $0.hours >= 36 } != nil
    }

    init() { load(); loadExtra() }

    func addExtraShift(_ shift: ExtraShift) { extraShifts.append(shift) }
    func removeExtraShift(_ id: UUID) { extraShifts.removeAll { $0.id == id } }

    private func save() {
        let data: [String: Any] = [
            "shift": shift.rawValue,
            "myShift": myShift.rawValue,
            "truck": truckNumber,
            "crew": selectedCrewIds.map(\.uuidString)
        ]
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.dictionary(forKey: key) else { return }
        if let s = data["myShift"] as? String, let sv = ShiftIdentifier(rawValue: s) { myShift = sv }
        if let s = data["shift"] as? String, let sv = ShiftIdentifier(rawValue: s) { shift = sv }
        else { shift = myShift }
        if let t = data["truck"] as? String { truckNumber = t }
        if let ids = data["crew"] as? [String] {
            selectedCrewIds = ids.compactMap { UUID(uuidString: $0) }
        }
    }

    private func saveExtra() {
        if let data = try? JSONEncoder().encode(extraShifts) {
            UserDefaults.standard.set(data, forKey: extraShiftsKey)
        }
    }

    private func loadExtra() {
        guard let data = UserDefaults.standard.data(forKey: extraShiftsKey),
              let decoded = try? JSONDecoder().decode([ExtraShift].self, from: data) else { return }
        extraShifts = decoded
    }
}
