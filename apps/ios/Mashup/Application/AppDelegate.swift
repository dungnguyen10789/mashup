import CoreDomain
import CoreInfra
import FirebaseCore
import FirebaseMessaging
import UIKit

/// UIKit application delegate responsible for:
/// - Bootstrapping Firebase
/// - Registering for APNs & FCM
/// - Bridging push notifications & deep links into the SwiftUI world via AppState
class AppDelegate: NSObject, UIApplicationDelegate {

	/// Called when the app has finished launching.
	/// Sets up Firebase, local notification permissions and FCM integration.
	func application(
		_ application: UIApplication,
		didFinishLaunchingWithOptions opts: [UIApplication.LaunchOptionsKey:
			Any]? = nil
	) -> Bool {

		FirebaseApp.configure()

		UNUserNotificationCenter.current().delegate = self

		let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
		UNUserNotificationCenter.current().requestAuthorization(
			options: authOptions
		) { _, _ in }

		application.registerForRemoteNotifications()

		Messaging.messaging().delegate = self
		return true
	}

	/// Called when APNs registration succeeds and returns a device token.
	/// The token is logged for debugging and forwarded to Firebase Messaging.
	func application(
		_ app: UIApplication,
		didRegisterForRemoteNotificationsWithDeviceToken token: Data
	) {
		AppDIContainer.shared.coreServices.logger.scoped(
			category: .notification
		).info("APNS Token = \(token)")
		Messaging.messaging().apnsToken = token
	}

	/// Called when APNs registration fails. Useful for debugging notification issues.
	func application(
		_ application: UIApplication,
		didFailToRegisterForRemoteNotificationsWithError error: Error
	) {
		AppDIContainer.shared.coreServices.logger.scoped(
			category: .notification
		).info("APNs register failed: \(error)")
	}
}

extension AppDelegate: UNUserNotificationCenterDelegate {
	// MARK: Notification handler
	/// Handles user tapping on a delivered push notification.
	/// Extracts deep link URL (if present) and forwards it to `AppState`.
	func userNotificationCenter(
		_ center: UNUserNotificationCenter,
		didReceive response: UNNotificationResponse
	) async {
		AppDIContainer.shared.coreServices.logger.scoped(
			category: .notification
		).info("Opened: \(response.notification.request.content.userInfo)")

		let userInfo = response.notification.request.content.userInfo
		// mashup://chats/123"
		if let urlString = userInfo["link"] as? String,
			let url = URL(string: urlString)
		{
			await MainActor.run {
				AppDIContainer.shared.appState.handleIncomingURL(url)
			}
		}
	}

	/// Controls how a notification is presented when the app is in the foreground.
	func userNotificationCenter(
		_ center: UNUserNotificationCenter,
		willPresent notification: UNNotification
	) async -> UNNotificationPresentationOptions {
		AppDIContainer.shared.coreServices.logger.scoped(
			category: .notification
		).info("Incomming: \(notification.request.content.userInfo)")

		return [.banner, .sound, .badge]
	}
}

	extension AppDelegate: MessagingDelegate {
	/// Receives the current FCM registration token and logs it for debugging.
	func messaging(
		_ messaging: Messaging,
		didReceiveRegistrationToken fcmToken: String?
	) {
		AppDIContainer.shared.coreServices.logger.scoped(
			category: .notification
		).info("Messaging token: \(fcmToken ?? "nil")")
	}
}
