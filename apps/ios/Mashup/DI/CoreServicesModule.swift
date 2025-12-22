import CoreDomain
import CoreInfra

/// Aggregates cross-cutting services that live for the entire app lifetime
/// and are shared across all feature modules.
///
/// This module is intentionally small and immutable so it can be easily
/// created once at startup and passed into `CoreDI`.
struct CoreServicesModule {
	/// Runtime configuration (base URL, environment, etc.).
	let config: AppConfigProtocol
	/// Root logger used to derive scoped loggers per category.
	let logger: LoggerProtocol
	/// Actor-based token storage backed by the iOS Keychain.
	let tokenStorage: KeychainTokenStorage
	/// Observable localization service controlling app language and Bundle overrides.
	let localizationService: LocalizationService
	/// Abstraction over local notification scheduling.
	let notificationService: NotificationServiceProtocol
	
	init() {
		let baseLogger = Logger()
		self.logger = baseLogger
		self.config = AppConfig()
		self.tokenStorage = KeychainTokenStorage()
		self.localizationService = LocalizationService(
			logger: baseLogger.scoped(category: .localization)
		)
		self.notificationService = NotificationService(
			logger: baseLogger.scoped(category: .notification)
		)
	}
}
