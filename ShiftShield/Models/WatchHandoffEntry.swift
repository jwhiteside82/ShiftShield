import Foundation

// MARK: - Watch Handoff Entry (voice notes received from Apple Watch)
// Note: HandoffEntry in HandoffDashboardView is non-Codable local state.
// WatchHandoffEntry is persisted in AppState and shown as a banner in HandoffDashboardView.

struct WatchHandoffEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    let transcription: String
    let priorityRaw: String   // "Normal" | "High" | "Urgent"

    init(id: UUID = UUID(), date: Date = .now, transcription: String, priorityRaw: String) {
        self.id = id
        self.date = date
        self.transcription = transcription
        self.priorityRaw = priorityRaw
    }

    var priorityLabel: String { priorityRaw }
    var shortPreview: String { String(transcription.prefix(80)) }
}
