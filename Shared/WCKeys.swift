import Foundation

// MARK: - Shared WatchConnectivity context keys
// Used by both ShiftShield (iPhone) and ShiftShieldWatch targets
// to guarantee consistent key names across applicationContext updates.

enum WCKeys {
    // Phone → Watch (shift status context)
    static let isOnShift       = "isOnShift"
    static let shiftLocation   = "shiftLocation"
    static let shiftStart      = "shiftStart"
    static let safetyScore     = "safetyScore"
    static let voiceNotes      = "voiceNotes"

    // Phone → Watch (readiness context)
    static let readinessScore  = "readinessScore"
    static let readinessPenalty = "readinessPenalty"

    // Watch → Phone (message type routing)
    static let messageType     = "type"
    static let typeCheckIn     = "checkIn"
    static let typeVoiceNote   = "voiceNote"
    static let typePostCall    = "postCall"
}
