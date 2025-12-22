import AuthDI
import AuthPresentation
import CoreDomain
import CoreInfra
import CoreUI
import SwiftUI

/// Root SwiftUI `App` entry point.
///
/// Responsibilities:
/// - Bridge UIKit AppDelegate lifecycle into SwiftUI
/// - Bootstraps DI via `AppDIContainer`
/// - Chooses which high-level flow to render (splash/auth/main) based on `AppState`.
@main
struct MashupApp: App {
	@UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

	/// Global DI container shared across the app.
	private let container = AppDIContainer.shared

	/// Observable app state driving the active root flow.
	@ObservedObject private var appState = AppDIContainer.shared.appState

	/// Observable localization service controlling the app locale.
	@ObservedObject private var localizationService = AppDIContainer.shared
		.coreServices
		.localizationService

	/// Root scene definition. Chooses which coordinator tree to render
	/// based on the current app state.
	var body: some Scene {
		WindowGroup {
			ZStack {
				switch appState.currentState {
				case .bootstrap:
					StoryboardSplashView()
						.onAppear { boostrap() }
						.transition(.blurCrossFade)
				case .auth:
					container.coreDI.makeAuthModule().makeAuthCoordinatorView()
						.transition(.zoomOut)

				case .main:
					MainCoordinatorView(container: container)
						.transition(.zoomOut)
				}
			}
			.ignoresSafeArea()
			.animation(.easeInOut(duration: 0.35), value: appState.currentState)
			.alert("Thông báo", isPresented: $appState.showAlert) {
				Button("OK", role: .cancel) {}
			} message: {
				Text(appState.alertMessage)
			}
			.onOpenURL { url in
				appState.handleIncomingURL(url)
			}
			.environment(\.locale, localizationService.currentLocale)
			.environment(\.localizationService, localizationService)
			.environment(\.userSessionService, container.coreDI.userSessionService)
		}
	}
}

extension MashupApp {
	/// Bootstraps the app by loading tokens from Keychain and
	/// deciding whether to start in the auth or main flow.
	private func boostrap() {
		Task {
			let (_, _, status) =
				await container.coreServices.tokenStorage
				.loadFromKeychain()

			switch status {
			case .isExpired:
				await appState.runBootstrap(hasToken: false)
			default:
				await appState.runBootstrap(hasToken: true)
			}
		}
	}
}
