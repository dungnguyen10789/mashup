import AuthDomain
import CoreDomain
import SwiftUI

@MainActor
public protocol AuthFactoryProtocol {
	func makeLoginView() -> LoginView
	func makeRegisterView() -> AnyView
	func makeForgotPasswordView() -> AnyView
}

public struct AuthFactory: AuthFactoryProtocol {
	private let router: AuthRouter
	private let loginUseCase: LoginUseCase
	private let notificationService: NotificationServiceProtocol

	public init(
		router: AuthRouter,
		notificationService: NotificationServiceProtocol,
		loginUseCase: LoginUseCase,
	) {
		self.router = router
		self.notificationService = notificationService
		self.loginUseCase = loginUseCase
	}

	public func makeLoginView() -> LoginView {
		let vm = LoginViewModel(
			useCase: loginUseCase,
			notificationService: notificationService
		)
		return LoginView(
			router: router,
			vm: vm,
		)
	}

	public func makeRegisterView() -> AnyView {
		AnyView(Text("Register Screen"))  // Sau này thay bằng View thật
	}

	public func makeForgotPasswordView() -> AnyView {
		AnyView(Text("Forgot Password Screen"))
	}
}
