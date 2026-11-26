import FirebaseMessaging
import UIKit
import UserNotifications

/// Push notifications through Firebase Cloud Messaging (replaces OneSignal).
///
/// Every device subscribes to the `all` topic, so Firebase campaigns
/// (Firebase console › Messaging) can reach everyone on a schedule, and
/// Analytics-based campaigns can target groups of users automatically.
final class PushNotifications: NSObject {
    static let shared = PushNotifications()

    /// Topic every install joins.
    static let everyoneTopic = "all"

    /// Call once at launch, after Firebase is configured.
    func configure(application: UIApplication) {
        // Without GoogleService-Info.plist (tests, CI) Firebase isn't running.
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else { return }
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self
        application.registerForRemoteNotifications()
    }

    /// Asks for permission (same moment as GetBend 1.0: at first launch).
    func requestPermission(completion: (() -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in
            DispatchQueue.main.async { completion?() }
        }
    }

    func didRegister(deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
}

extension PushNotifications: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard fcmToken != nil else { return }
        messaging.subscribe(toTopic: Self.everyoneTopic)
    }
}

extension PushNotifications: UNUserNotificationCenterDelegate {
    /// Shows notifications while the app is open too.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // The workout's own "done" alert isn't needed while the app is open.
        if notification.request.identifier == "workout-done" { return completionHandler([]) }
        completionHandler([.banner, .sound, .list])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}

#if DEBUG
/// Debug-only helpers behind Settings › Notifications (debug).
extension PushNotifications {
    /// Permission, APNs and Firebase state in one line each.
    func debugStatus() async -> [String] {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        let permission: String
        switch settings.authorizationStatus {
        case .authorized: permission = "allowed"
        case .denied: permission = "denied (turn on in the Settings app)"
        case .notDetermined: permission = "not asked yet"
        case .provisional: permission = "provisional"
        case .ephemeral: permission = "ephemeral"
        @unknown default: permission = "unknown"
        }
        var lines = ["Permission: \(permission)"]
        let firebaseOn = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil
        lines.append("Firebase: \(firebaseOn ? "configured" : "missing GoogleService-Info.plist")")
        if firebaseOn {
            lines.append("APNs token: \(Messaging.messaging().apnsToken == nil ? "none (simulator, or APNs key not in Firebase)" : "received")")
        }
        return lines
    }

    /// The FCM token, for Firebase › Messaging › "Send test message".
    func debugFCMToken() async -> String? {
        guard Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist") != nil else { return nil }
        return try? await Messaging.messaging().token()
    }

    /// A local notification in `seconds`, to check banners and sounds.
    func debugScheduleLocalTest(after seconds: TimeInterval = 5) async -> Bool {
        let center = UNUserNotificationCenter.current()
        if await center.notificationSettings().authorizationStatus == .notDetermined {
            _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
        }
        let content = UNMutableNotificationContent()
        content.title = "Time to stretch 🧘"
        content.body = "A few minutes today keeps you flexible. Your routine is ready."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        let request = UNNotificationRequest(identifier: "debug-test", content: content, trigger: trigger)
        do { try await center.add(request); return true } catch { return false }
    }
}
#endif
