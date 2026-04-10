import Foundation
import WatchConnectivity

// MARK: - Watch Connectivity (shared singleton for Watch side)

final class WatchConnectivity: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchConnectivity()

    @Published var lastConfirmation: String = ""
    @Published var readinessScore: Int = 0
    @Published var readinessPenalty: Int = 0

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    // MARK: - Send to iPhone

    func sendCheckIn(heaviness: Int, teamSupport: Int, bandwidth: Int) {
        guard WCSession.default.isReachable else { queueCheckIn(heaviness: heaviness, teamSupport: teamSupport, bandwidth: bandwidth); return }
        let payload: [String: Any] = [
            "type": "checkIn",
            "heaviness": heaviness,
            "teamSupport": teamSupport,
            "bandwidth": bandwidth,
            "date": Date().timeIntervalSince1970
        ]
        WCSession.default.sendMessage(payload, replyHandler: { reply in
            DispatchQueue.main.async {
                self.lastConfirmation = reply["status"] as? String ?? "saved"
            }
        }, errorHandler: { _ in
            self.queueCheckIn(heaviness: heaviness, teamSupport: teamSupport, bandwidth: bandwidth)
        })
    }

    func sendVoiceNote(transcription: String, priority: String) {
        let payload: [String: Any] = [
            "type": "voiceNote",
            "transcription": transcription,
            "priority": priority,
            "date": Date().timeIntervalSince1970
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

    func sendPostCallCheckIn(callTypeRaw: String, stressImpact: Int, emotionalLoad: Int, needsSupport: Bool) {
        let payload: [String: Any] = [
            "type": "postCall",
            "callType": callTypeRaw,
            "stressImpact": stressImpact,
            "emotionalLoad": emotionalLoad,
            "needsSupport": needsSupport,
            "date": Date().timeIntervalSince1970
        ]
        if WCSession.default.isReachable {
            WCSession.default.sendMessage(payload, replyHandler: { reply in
                DispatchQueue.main.async {
                    self.lastConfirmation = reply["status"] as? String ?? "saved"
                    if let score = reply["adjustedScore"] as? Int {
                        self.readinessScore = score
                    }
                }
            }, errorHandler: { _ in
                try? WCSession.default.updateApplicationContext(payload)
            })
        } else {
            try? WCSession.default.updateApplicationContext(payload)
        }
    }

    // MARK: - Queuing via UserDefaults (offline fallback)

    private func queueCheckIn(heaviness: Int, teamSupport: Int, bandwidth: Int) {
        let payload: [String: Any] = [
            "type": "checkIn",
            "heaviness": heaviness,
            "teamSupport": teamSupport,
            "bandwidth": bandwidth,
            "date": Date().timeIntervalSince1970
        ]
        try? WCSession.default.updateApplicationContext(payload)
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {}

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        DispatchQueue.main.async {
            if let score = applicationContext["readinessScore"] as? Int {
                self.readinessScore = score
            }
            if let penalty = applicationContext["readinessPenalty"] as? Int {
                self.readinessPenalty = penalty
            }
        }
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        DispatchQueue.main.async {
            if let score = message["readinessScore"] as? Int {
                self.readinessScore = score
            }
            if let penalty = message["readinessPenalty"] as? Int {
                self.readinessPenalty = penalty
            }
        }
    }
}
