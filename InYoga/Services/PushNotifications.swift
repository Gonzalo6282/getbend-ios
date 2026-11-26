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
        completionHandler([.banner, .sound, .list])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        completionHandler()
    }
}
