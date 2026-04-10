import SwiftUI

@main
struct ShiftShieldWatchApp: App {
    @StateObject private var connectivity = WatchConnectivity.shared

    var body: some Scene {
        WindowGroup {
            WatchHomeView()
                .environmentObject(connectivity)
        }
    }
}
