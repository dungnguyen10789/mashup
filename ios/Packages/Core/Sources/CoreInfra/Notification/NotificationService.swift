import Foundation
import UIKit
import CoreDomain

/// Concrete implementation of `NotificationServiceProtocol` backed by
/// `UNUserNotificationCenter`.
public struct NotificationService: NotificationServiceProtocol {
	private let logger: LoggerProtocol

	public init(logger: LoggerProtocol) {
		self.logger = logger
	}

	public func scheduleLocalNotification(
		title: String,
		body: String,
		link: String? = nil,
		after seconds: TimeInterval?
	) {
		// Build notification content
		let content = UNMutableNotificationContent()
		content.title = title
		content.body = body
		content.sound = .default
		if let link = link {
			content.userInfo = [
				"link": link
			]
		}

		// Trigger
		let trigger = UNTimeIntervalNotificationTrigger(
			timeInterval: seconds ?? 0.5,
			repeats: false
		)

		// Request
		let request = UNNotificationRequest(
			identifier: UUID().uuidString,
			content: content,
			trigger: trigger
		)

		// Add to center
		UNUserNotificationCenter.current().add(request) { error in
			if let error = error {
				logger.error(
					"Failed to schedule local notification",
					error: error.localizedDescription
				)
			} else {
				logger.info(
					"Notification scheduled",
				)
			}
		}
	}
}
