import Foundation
import WatchConnectivity

// MARK: - Watch Connectivity (shared singleton for Watch side)

final class WatchConnectivity: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchConnectivity()

    // Readiness
    @Published var readinessScore:   Int = 0
    @Published var readinessPenalty: Int = 0

    // Shift context (from iPhone applicationContext)
    @Published var isOnShift:      Bool   = false
    @Published var shiftLocation:  String = ""
    @Published var shiftStart:     Date?  = nil
    @Published var safetyScore:    Int    = 0
    @Published var voiceNotes:     [SharedVoiceNote] = []

    @Published var lastConfirmation: String = ""

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: - Send to iPhone

    func sendCheckIn(heaviness: Int, teamSupport: Int, bandwidth: Int) {
        let payload: [String: Any] = [
            WCKeys.messageType: WCKeys.typeCheckIn,
            "heaviness":   heaviness,
            "teamSupport": teamSupport,
            "bandwidth":   bandwidth,
            "date":        Date().timeIntervalSince1970
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: { reply in
                DispatchQueue.main.async {
                    self.lastConfirmation = reply["status"] as? String ?? "saved"
                }
            }, errorHandler: { _ in
                try? WCSession.default.updateApplicationContext(payload)
            })
        } else {
            try? WCSession.default.updateApplicationContext(payload)
        }
    }

    func sendVoiceNote(transcription: String, priority: String) {
        let payload: [String: Any] = [
            WCKeys.messageType: WCKeys.typeVoiceNote,
            "transcription": transcription,
            "priority":      priority,
            "date":          Date().timeIntervalSince1970
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: { reply in
                DispatchQueue.main.async {
                    self.lastConfirmation = reply["status"] as? String ?? "saved"
                }
            }, errorHandler: { _ in
                try? WCSession.default.updateApplicationContext(payload)
            })
        } else {
            try? WCSession.default.updateApplicationContext(payload)
        }
    }

    func sendPostCallCheckIn(callTypeRaw: String,
                             stressImpact: Int,
                             emotionalLoad: Int,
                             needsSupport: Bool) {
        let payload: [String: Any] = [
            WCKeys.messageType: WCKeys.typePostCall,
            "callType":     callTypeRaw,
            "stressImpact": stressImpact,
            "emotionalLoad": emotionalLoad,
            "needsSupport": needsSupport,
            "date":         Date().timeIntervalSince1970
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: { reply in
                DispatchQueue.main.async {
                    self.lastConfirmation = reply["status"] as? String ?? "saved"
                    if let score = reply["adjustedScore"] as? Int {
                        self.readinessScore = score
                        self.safetyScore    = score
                    }
                }
            }, errorHandler: { _ in
                try? WCSession.default.updateApplicationContext(payload)
            })
        } else {
            try? WCSession.default.updateApplicationContext(payload)
        }
    }

    // MARK: - Apply context from iPhone

    private func applyContext(_ ctx: [String: Any]) {
        if let score   = ctx[WCKeys.readinessScore]   as? Int  { readinessScore   = score }
        if let penalty = ctx[WCKeys.readinessPenalty] as? Int  { readinessPenalty = penalty }
        if let onShift = ctx[WCKeys.isOnShift]        as? Bool { isOnShift        = onShift }
        if let loc     = ctx[WCKeys.shiftLocation]    as? String { shiftLocation  = loc }
        if let start   = ctx[WCKeys.shiftStart]       as? Double {
            shiftStart = Date(timeIntervalSince1970: start)
        }
        if let safety  = ctx[WCKeys.safetyScore]      as? Int  { safetyScore      = safety }
        if let data    = ctx[WCKeys.voiceNotes]        as? Data,
           let notes   = try? JSONDecoder().decode([SharedVoiceNote].self, from: data) {
            voiceNotes = notes
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession,
                 activationDidCompleteWith activationState: WCSessionActivationState,
                 error: Error?) {
        // Apply any cached context that arrived before activation completed
        let cached = WCSession.default.receivedApplicationContext
        if !cached.isEmpty {
            DispatchQueue.main.async { self.applyContext(cached) }
        }
    }

    func session(_ session: WCSession,
                 didReceiveApplicationContext applicationContext: [String: Any]) {
        DispatchQueue.main.async { self.applyContext(applicationContext) }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        DispatchQueue.main.async { self.applyContext(message) }
    }
}
