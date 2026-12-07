import Foundation
import UserNotifications
#if os(watchOS)
import WatchKit
#endif

enum NotificationManager {
    private static let lastNotificationKey = "somno.lastIllusionNotification"

    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func notifyIfIllusion(_ snapshot: DetectorSnapshot) {
        guard snapshot.state == .illusion else { return }
        let defaults = UserDefaults.standard
        let lastSent = defaults.object(forKey: lastNotificationKey) as? Date ?? .distantPast
        guard Date().timeIntervalSince(lastSent) > 3600 else { return }
        defaults.set(Date(), forKey: lastNotificationKey)

        #if os(watchOS)
        WKInterfaceDevice.current().play(.notification)
        #endif

        let content = UNMutableNotificationContent()
        content.title = "Somno"
        content.body = String(localized: "You feel fine, but your performance is below your normal. Got a minute for a check?")
        content.sound = .default
        let request = UNNotificationRequest(identifier: "illusion-\(Date().timeIntervalSince1970)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { _ in }
    }
}

final class ForegroundNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ForegroundNotificationDelegate()

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
}
