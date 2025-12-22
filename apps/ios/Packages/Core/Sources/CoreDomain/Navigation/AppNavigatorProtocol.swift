/// Minimal navigation abstraction used by the root of the app
/// to switch between high-level flows.
public protocol AppNavigatorProtocol: AnyObject {
	/// Navigate to the authentication flow.
	func toAuth()
	/// Navigate to the main authenticated flow.
	func toMain()
}
