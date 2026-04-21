import Foundation

// MARK: - I.M.S.A.F.E. Model

struct IMSAFEEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let illness: IMSAFEFactor
    let medication: IMSAFEFactor
    let stress: IMSAFEFactor
    let alcohol: IMSAFEFactor
    let fatigue: IMSAFEFactor
    let eating: IMSAFEFactor
    let notes: String

    init(
        id: UUID = UUID(),
        date: Date = .now,
        illness: IMSAFEFactor,
        medication: IMSAFEFactor,
        stress: IMSAFEFactor,
        alcohol: IMSAFEFactor,
        fatigue: IMSAFEFactor,
        eating: IMSAFEFactor,
        notes: String = ""
    ) {
        self.id = id
        self.date = date
        self.illness = illness
        self.medication = medication
        self.stress = stress
        self.alcohol = alcohol
        self.fatigue = fatigue
        self.eating = eating
        self.notes = notes
    }

    /// true = concern flagged in any factor
    var hasConcern: Bool {
        [illness, medication, stress, alcohol, fatigue, eating].contains { $0.level == .concern || $0.level == .warning }
    }

    var concernCount: Int {
        [illness, medication, stress, alcohol, fatigue, eating].filter { $0.level != .clear }.count
    }
}

struct IMSAFEFactor: Codable {
    let level: IMSAFELevel
    let detail: String

    static func clear(_ detail: String = "") -> IMSAFEFactor { .init(level: .clear, detail: detail) }
    static func warning(_ detail: String = "") -> IMSAFEFactor { .init(level: .warning, detail: detail) }
    static func concern(_ detail: String = "") -> IMSAFEFactor { .init(level: .concern, detail: detail) }
}

enum IMSAFELevel: String, Codable, CaseIterable {
    case clear    = "clear"
    case warning  = "warning"
    case concern  = "concern"
}

// MARK: - Letter Definition

struct IMSAFELetter: Identifiable {
    let id: String
    let letter: String
    let word: String
    let question: String
    let icon: String
    let exampleConcern: String
}

enum IMSAFEData {
    static let letters: [IMSAFELetter] = [
        IMSAFELetter(
            id: "I",
            letter: "I",
            word: "Illness",
            question: "Am I suffering from any illness or symptoms?",
            icon: "thermometer.medium",
            exampleConcern: "Fever, nausea, headache, congestion, or any acute symptoms"
        ),
        IMSAFELetter(
            id: "M",
            letter: "M",
            word: "Medication",
            question: "Am I taking any medication that could impair my performance?",
            icon: "pill.fill",
            exampleConcern: "Antihistamines, sedatives, opioids, or any medication with drowsiness warnings"
        ),
        IMSAFELetter(
            id: "S",
            letter: "S",
            word: "Stress",
            question: "Am I experiencing significant psychological or emotional stress?",
            icon: "brain.head.profile",
            exampleConcern: "Family conflict, financial pressure, grief, anxiety, or mental overload"
        ),
        IMSAFELetter(
            id: "A",
            letter: "A",
            word: "Alcohol",
            question: "Have I consumed alcohol or substances within the last 8 hours?",
            icon: "exclamationmark.triangle.fill",
            exampleConcern: "Any alcohol within 8 hrs, or hangover effects within 24 hrs"
        ),
        IMSAFELetter(
            id: "F",
            letter: "F",
            word: "Fatigue",
            question: "Am I adequately rested for this shift?",
            icon: "moon.zzz.fill",
            exampleConcern: "Less than 6 hrs of sleep, working back-to-back shifts, or feeling drowsy"
        ),
        IMSAFELetter(
            id: "E",
            letter: "E",
            word: "Eating",
            question: "Have I eaten adequately and am I properly hydrated?",
            icon: "fork.knife",
            exampleConcern: "Skipped meals, low blood sugar, or inadequate fluid intake"
        ),
    ]
}
