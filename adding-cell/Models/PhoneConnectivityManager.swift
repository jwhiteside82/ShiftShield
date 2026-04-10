import Foundation
import WatchConnectivity

// MARK: - Phone-side WatchConnectivity Manager

final class PhoneConnectivityManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = PhoneConnectivityManager()

    private var appState: AppState?

    private override init() {
        super.init()
        if WCSession.isSupported() {
            WCSession.default.delegate = self
            WCSession.default.activate()
        }
    }

    func attach(appState: AppState) {
        self.appState = appState
        pushReadinessUpdate()
    }

    // MARK: - Push readiness to Watch

    func pushReadinessUpdate() {
        guard WCSession.default.activationState == .activated else { return }
        let score = appState?.adjustedReadinessScore ?? 0
        let penalty = appState?.shiftReadinessPenalty ?? 0
        let ctx: [String: Any] = [
            "readinessScore": score,
            "readinessPenalty": penalty
        ]
        try? WCSession.default.updateApplicationContext(ctx)
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async { self.pushReadinessUpdate() }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}
    func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }

    func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        guard let type = message["type"] as? String else {
            replyHandler(["status": "unknown"])
            return
        }
        DispatchQueue.main.async { [weak self] in
            guard let self, let state = self.appState else { replyHandler(["status": "error"]); return }
            switch type {
            case "checkIn":
                self.handleCheckIn(message: message, state: state)
                replyHandler(["status": "saved"])

            case "voiceNote":
                self.handleVoiceNote(message: message, state: state)
                replyHandler(["status": "saved"])

            case "postCall":
                self.handlePostCall(message: message, state: state)
                let adjusted = state.adjustedReadinessScore
                replyHandler(["status": "saved", "adjustedScore": adjusted])
                self.pushReadinessUpdate()

            default:
                replyHandler(["status": "unknown"])
            }
        }
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let type = applicationContext["type"] as? String else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, let state = self.appState else { return }
            switch type {
            case "checkIn":   self.handleCheckIn(message: applicationContext, state: state)
            case "voiceNote": self.handleVoiceNote(message: applicationContext, state: state)
            case "postCall":  self.handlePostCall(message: applicationContext, state: state)
            default: break
            }
        }
    }

    // MARK: - Handlers

    private func handleCheckIn(message: [String: Any], state: AppState) {
        let heaviness   = message["heaviness"]   as? Int ?? 3
        let teamSupport = message["teamSupport"] as? Int ?? 3
        let bandwidth   = message["bandwidth"]   as? Int ?? 3
        let date = (message["date"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? .now
        let entry = WellnessCheckIn(date: date, heaviness: heaviness, teamSupport: teamSupport, bandwidth: bandwidth, note: "📱 From Apple Watch")
        state.addCheckIn(entry)
    }

    private func handleVoiceNote(message: [String: Any], state: AppState) {
        let transcription = message["transcription"] as? String ?? ""
        let priorityStr   = message["priority"]       as? String ?? "Normal"
        let date = (message["date"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? .now
        let entry = WatchHandoffEntry(date: date, transcription: transcription, priorityRaw: priorityStr)
        state.addHandoffEntry(entry)
    }

    private func handlePostCall(message: [String: Any], state: AppState) {
        let callTypeRaw   = message["callType"]      as? String ?? "Other"
        let stressImpact  = message["stressImpact"]  as? Int ?? 3
        let emotionalLoad = message["emotionalLoad"] as? Int ?? 3
        let needsSupport  = message["needsSupport"]  as? Bool ?? false
        let date = (message["date"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? .now
        let callType = CallType.allCases.first { $0.rawValue == callTypeRaw } ?? .other
        let entry = PostCallCheckIn(date: date, callType: callType, stressImpact: stressImpact, emotionalLoad: emotionalLoad, needsSupport: needsSupport, note: "⌚ From Apple Watch")
        state.addPostCallCheckIn(entry)
    }
}
