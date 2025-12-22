import AuthData
import AuthDomain
import AuthPresentation
import CoreDomain
import SwiftUI

public struct AuthDI {
	private let router: AuthRouter
	private let repository: AuthRepositoryProtocol
	private let notificationService: NotificationServiceProtocol
	private let logger: LoggerProtocol

	public init(
		repository: AuthRepositoryProtocol,
		notificationService: NotificationServiceProtocol,
		logger: LoggerProtocol
	) {
		self.repository = repository
		self.notificationService = notificationService
		self.logger = logger
		self.router = AuthRouter(logger: logger)
	}

	@MainActor
	public func makeAuthCoordinatorView() -> some View {
		let loginUseCase = LoginUseCase(repository: repository)

		let factory = AuthFactory(
			router: router,
			notificationService: notificationService,
			loginUseCase: loginUseCase,
		)

		return AuthCoordinatorView(router: router, factory: factory)
	}
}
