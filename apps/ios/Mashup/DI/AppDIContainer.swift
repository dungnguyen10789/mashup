import CoreInfra
import Foundation
	/// Top-level dependency container for the iOS app.
///
/// This type wires together long-lived, process-wide services
/// and exposes them via a singleton-style `shared` instance.
class AppDIContainer {
	/// Global shared instance used from SwiftUI and AppDelegate.
	static let shared = AppDIContainer()

	/// Core cross-cutting services (logger, config, token storage, localization, notifications).
	let coreServices: CoreServicesModule
	/// Composition root for Core + feature modules.
	let coreDI: CoreDI
	/// Global app state driving the root SwiftUI navigation.
	let appState: AppState

	init() {
		appState = AppState()
		coreServices = CoreServicesModule()
		coreDI = CoreDI(coreServices: coreServices)
		
		Task {
			await InstallGuard.clearKeychainIfNeeded {
				await self.coreServices.tokenStorage.clear()
			}
		}
	}
}
