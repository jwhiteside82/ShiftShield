import Foundation

// MARK: - SharedVoiceNote
// Codable model shared between iPhone and Watch targets.
// Encoded as JSON and sent via WCKeys.voiceNotes in applicationContext.

struct SharedVoiceNote: Identifiable, Codable, Hashable {
    let id: UUID
    let date: TimeInterval      // Date().timeIntervalSince1970
    let transcription: String
    let priority: String        // "Normal" | "High" | "Urgent"

    init(id: UUID = UUID(),
         date: TimeInterval = Date().timeIntervalSince1970,
         transcription: String,
         priority: String = "Normal") {
        self.id = id
        self.date = date
        self.transcription = transcription
        self.priority = priority
    }

    var displayDate: Date { Date(timeIntervalSince1970: date) }
    var shortPreview: String { String(transcription.prefix(80)) }
}
