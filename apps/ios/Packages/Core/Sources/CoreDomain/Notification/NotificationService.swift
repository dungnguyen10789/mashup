import Foundation

/// Abstraction for scheduling local notifications.
///
/// Concrete implementation lives in CoreInfra.
public protocol NotificationServiceProtocol {
	/// Schedule a local notification.
	/// - Parameters:
	///   - title: Notification title.
	///   - body: Notification body.
	///   - link: Optional deep link URL encoded in `userInfo`.
	///   - seconds: Optional delay in seconds before the notification fires.
	func scheduleLocalNotification(
		title: String,
		body: String,
		link: String?,
		after seconds: TimeInterval?
	)
}
