import Foundation

/// Centralized list of notification names used across the app.
public extension Notification.Name {
	/// Posted when an auth session becomes invalid (e.g. token refresh failed).
	static let didUnauthorized = Notification.Name("didUnauthorized")
	/// Posted when the user successfully authenticates.
	static let didAuthorized = Notification.Name("didAuthorized")
	
	/// Posted by `AppState` when a deep link is received and should be
	/// forwarded to interested feature routers.
	static let didReceiveDeepLink = Notification.Name(
		"vn.dna.mashup.didReceiveDeepLink"
	)
	
	/// Posted when the app language changes.
	static let languageDidChange = Notification.Name("languageDidChange")
	
	/// Request emitted by feature routers when a given main tab should
	/// become active (e.g. to ensure deeplink navigation is visible).
	///
	/// - object: `MainTabRequest` containing the desired tab index.
	static let shouldSwitchMainTab = Notification.Name("shouldSwitchMainTab")
}
