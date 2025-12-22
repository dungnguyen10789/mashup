import Combine
import CoreDomain
import SwiftUI

/// Global application state used by the root SwiftUI tree.
///
/// Responsibilities:
/// - Track high-level app phase (bootstrap/auth/main)
/// - React to global auth notifications (didAuthorized/didUnauthorized)
/// - Coordinate deep link delivery to feature routers
class AppState: ObservableObject, AppNavigatorProtocol {
	enum AppStateCase: Hashable {
		case bootstrap
		case auth
		case main
	}

	/// Current high-level phase of the app (splash/authenticated/etc.).
	@Published var currentState: AppStateCase = .bootstrap
	
	/// Stored deep link payload that arrived while the app was not yet in `.main` state.
	private var pendingPayload: DeepLinkPayload?
	
	/// Whether a global alert should be shown.
	@Published var showAlert: Bool = false
	/// Message content for the global alert.
	@Published var alertMessage: String = ""

	/// Bag of Combine subscriptions used to observe NotificationCenter events.
	private var cancellables = Set<AnyCancellable>()
	
	init() {
		setupObservers()
	}

	/// Subscribes to global auth-related notifications and updates app state accordingly.
	private func setupObservers() {
		NotificationCenter.default.publisher(for: .didUnauthorized)
			.receive(on: RunLoop.main)
			.sink { [weak self] notification in
				guard let self = self else { return }

				toAuth()
				
				if let message = notification.object as? String {
					DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
						self.alertMessage = message
						self.showAlert = true
					}
				}
			}
			.store(in: &cancellables)

		
		NotificationCenter.default.publisher(for: .didAuthorized)
			.receive(on: RunLoop.main)
			.sink { [weak self] _ in
				guard let self = self else { return }
				
				toMain()
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
					self.triggerPendingDeepLinkIfNeeded()
				}
			}
			.store(in: &cancellables)
	}

	/// Decides which initial flow to show after bootstrap based on token availability.
	/// If a token is present, transitions to `.main` and later triggers any pending deep links.
	func runBootstrap(hasToken: Bool) async {
		currentState = hasToken ? .main : .auth
		if(hasToken) {
			DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
				self.triggerPendingDeepLinkIfNeeded()
			}
		}
	}

	/// Transition to the main authenticated flow.
	func toMain() {
		currentState = .main
	}

	/// Transition to the authentication flow.
	func toAuth() {
		currentState = .auth
	}
}


extension AppState {
	// MARK: - handle notification & deeplink
	
	/// Handles incoming deep link URLs from App or Notification delegate.
	///
	/// If the app is already in `.main`, the deep link is forwarded immediately.
	/// Otherwise, it is stored and delivered after we reach `.main`.
	func handleIncomingURL(_ url: URL) {
		let payload = DeepLinkPayload(url: url)
		
		if currentState == .main {
			NotificationCenter.default.post(name: .didReceiveDeepLink, object: payload)
		} else {
			self.pendingPayload = payload
		}
	}
	
	/// If a deep link was received while the app was not ready, deliver it now.
	func triggerPendingDeepLinkIfNeeded() {
		guard currentState == .main, let payload = pendingPayload else { return }
		NotificationCenter.default.post(name: .didReceiveDeepLink, object: payload)
		self.pendingPayload = nil
	}
}
