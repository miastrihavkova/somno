import SwiftUI
import UserNotifications

@main
struct SomnoApp: App {
    @StateObject private var store = DetectorStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        UNUserNotificationCenter.current().delegate = ForegroundNotificationDelegate.shared
        NotificationManager.requestPermission()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .tint(SomnoColor.alert)
                .task { await store.refresh() }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task { await store.refresh() }
            }
        }
    }
}
