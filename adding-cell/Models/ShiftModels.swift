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
        case .a: return Color(red: 0.18, green: 0.83, blue: 0.75)
        case .b: return Color(red: 0.55, green: 0.60, blue: 1.00)
        case .c: return Color(red: 1.00, green: 0.72, blue: 0.30)
        }
    }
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

// MARK: - Full Crew Roster

enum CrewRoster {
    static let all: [CrewRosterMember] = [
        .init(lastName: "Whiteside",   license: "Paramedic"),
        .init(lastName: "Unruh",       license: "FTO/Paramedic"),
        .init(lastName: "Smith",       license: "Paramedic"),
        .init(lastName: "Coker",       license: "Paramedic"),
        .init(lastName: "Turner",      license: "FTO/Paramedic"),
        .init(lastName: "Steinle",     license: "FTO/Paramedic"),
        .init(lastName: "Barker",      license: "FTO/Paramedic"),
        .init(lastName: "Q. Cox",      license: "FTO/Paramedic"),
        .init(lastName: "Neises",      license: "FTO/Paramedic"),
        .init(lastName: "Schroeder",   license: "FTO/AEMT"),
        .init(lastName: "Troughton",   license: "Paramedic"),
        .init(lastName: "McConnell",   license: "Paramedic"),
        .init(lastName: "J. Cox",      license: "EMT"),
        .init(lastName: "Daniels",     license: "FTO/Paramedic"),
        .init(lastName: "Bylan",       license: "Paramedic"),
        .init(lastName: "Sullivan",    license: "FTO/AEMT"),
        .init(lastName: "L. Rhoads",   license: "EMT"),
        .init(lastName: "Upchurch",    license: "EMT"),
        .init(lastName: "Corby",       license: "EMT"),
        .init(lastName: "Stinil",      license: "EMT"),
        .init(lastName: "Snyder",      license: "EMT"),
        .init(lastName: "Bratton",     license: "EMT"),
        .init(lastName: "Reeves",      license: "EMT"),
        .init(lastName: "Hensley",     license: "AEMT"),
        .init(lastName: "Larraga",     license: "Paramedic"),
        .init(lastName: "Knight",      license: "EMT"),
        .init(lastName: "Ferguson",    license: "EMT"),
        .init(lastName: "Chesney",     license: "EMT"),
        .init(lastName: "Forrest",     license: "EMT"),
        .init(lastName: "D. Rhodes",   license: "EMT"),
        .init(lastName: "Rea",         license: "EMT"),
        .init(lastName: "Marler",      license: "Paramedic"),
        .init(lastName: "Woodruff",    license: "Paramedic"),
    ]
}

// MARK: - Shift Configuration (persisted)

class ShiftConfig: ObservableObject {
    static let shared = ShiftConfig()
    private let key = "shift_config"

    @Published var shift: ShiftIdentifier = .a {
        didSet { save() }
    }
    @Published var truckNumber: String = "" {
        didSet { save() }
    }
    @Published var selectedCrewIds: [UUID] = [] {
        didSet { save() }
    }

    var selectedCrew: [CrewRosterMember] {
        selectedCrewIds.compactMap { id in CrewRoster.all.first { $0.id == id } }
    }

    init() { load() }

    private func save() {
        let data: [String: Any] = [
            "shift": shift.rawValue,
            "truck": truckNumber,
            "crew": selectedCrewIds.map(\.uuidString)
        ]
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.dictionary(forKey: key) else { return }
        if let s = data["shift"] as? String, let sv = ShiftIdentifier(rawValue: s) { shift = sv }
        if let t = data["truck"] as? String { truckNumber = t }
        if let ids = data["crew"] as? [String] {
            selectedCrewIds = ids.compactMap { UUID(uuidString: $0) }
        }
    }
}
