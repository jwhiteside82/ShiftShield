import UserNotifications
import SwiftUI

// MARK: - Notification Manager

final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        refreshStatus()
    }

    // MARK: - Permission

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                NSLog("[NotificationManager] Permission error: %@", error.localizedDescription)
            }
            DispatchQueue.main.async { self.refreshStatus() }
        }
    }

    func refreshStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.authorizationStatus = settings.authorizationStatus
            }
        }
    }

    // MARK: - Low Readiness Alert

    /// Fires a local notification when readiness drops below 50.
    func sendLowReadinessAlert(score: Int) {
        guard authorizationStatus == .authorized else { return }

        let content = UNMutableNotificationContent()
        content.title = "⚠️ Low Readiness Score"
        content.body = "Your readiness is \(score)/100. Consider notifying your on-duty supervisor before your shift."
        content.sound = .defaultCritical
        content.categoryIdentifier = "LOW_READINESS"

        // Deliver immediately (0.5s delay avoids system race)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "low_readiness_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                NSLog("[NotificationManager] Failed to schedule: %@", error.localizedDescription)
            }
        }
    }

    // MARK: - Supervisor Threshold Alert

    /// Fires when an employee's adjusted readiness dips below the configured supervisor threshold.
    func sendSupervisorThresholdAlert(score: Int, threshold: Int) {
        guard authorizationStatus == .authorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "🚨 Supervisor Alert: Readiness Low"
        content.body = "A crew member's readiness dropped to \(score)/100 (threshold \(threshold)). Consider a welfare check."
        content.sound = .defaultCritical
        content.categoryIdentifier = "SUPERVISOR_THRESHOLD"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "supervisor_threshold_\(Date().timeIntervalSince1970)",
            content: content, trigger: trigger
        )
        UNUserNotificationCenter.current().add(request) { err in
            if let err = err { NSLog("[NotificationManager] Supervisor alert error: %@", err.localizedDescription) }
        }
    }

    // MARK: - Check-On-Me Alert

    /// Fires when an employee explicitly requests a welfare check from their supervisor.
    func sendCheckOnMeAlert(reason: CheckOnMeReason, note: String?) {
        guard authorizationStatus == .authorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "🆘 Check‑On‑Me Request"
        content.subtitle = reason.rawValue
        if let note = note, !note.isEmpty {
            content.body = "Crew member needs a check: \(note)"
        } else {
            content.body = "A crew member requested a welfare check. Please reach out."
        }
        content.sound = .defaultCritical
        content.interruptionLevel = .timeSensitive
        content.categoryIdentifier = "CHECK_ON_ME"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "check_on_me_\(Date().timeIntervalSince1970)",
            content: content, trigger: trigger
        )
        UNUserNotificationCenter.current().add(request) { err in
            if let err = err { NSLog("[NotificationManager] Check-on-me error: %@", err.localizedDescription) }
        }
    }

    // MARK: - Peer Support Alert

    /// Fires when an employee requests help from a specific peer support member.
    func sendPeerSupportAlert(memberName: String) {
        guard authorizationStatus == .authorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "🤝 Peer Support Request"
        content.subtitle = "Requested: \(memberName)"
        content.body = "A crew member is seeking peer support. Please reach out when you can."
        content.sound = .defaultCritical
        content.interruptionLevel = .timeSensitive
        content.categoryIdentifier = "PEER_SUPPORT"

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "peer_support_\(Date().timeIntervalSince1970)",
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request) { err in
            if let err = err { NSLog("[NotificationManager] Peer support alert error: %@", err.localizedDescription) }
        }
    }

    // MARK: - Shift Change Reminder
    /// Schedules a daily 0800 reminder for shift change.
    func scheduleShiftChangeReminder() {
        guard authorizationStatus == .authorized else { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["shift_change_0800"])

        let content = UNMutableNotificationContent()
        content.title = "🚑 Shift Change — 0800 HRS"
        content.body = "Time to complete your Shift Checklist and brief your crew."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = 8
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "shift_change_0800", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                NSLog("[NotificationManager] Shift reminder error: %@", error.localizedDescription)
            }
        }
    }

    // MARK: - Delegate

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .badge])
    }
}
