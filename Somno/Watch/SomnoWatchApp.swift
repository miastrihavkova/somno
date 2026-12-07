import SwiftUI
import UserNotifications

@main
struct SomnoWatchApp: App {
    @StateObject private var store = DetectorStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        UNUserNotificationCenter.current().delegate = ForegroundNotificationDelegate.shared
        NotificationManager.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                WatchHomeView()
            }
            .environmentObject(store)
            .task { await store.refresh() }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task { await store.refresh() }
            }
        }
    }
}
