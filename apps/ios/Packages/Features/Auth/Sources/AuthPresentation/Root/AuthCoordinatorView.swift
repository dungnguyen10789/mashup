import AuthDomain
import CoreDomain
import SwiftUI

public struct AuthCoordinatorView: View {
	@StateObject private var router: AuthRouter
	
	private let factory: AuthFactoryProtocol

	public init(router: AuthRouter, factory: AuthFactoryProtocol) {
		_router = StateObject(wrappedValue: router)
		self.factory = factory
	}

	public var body: some View {
		NavigationStack(path: $router.path) {
			factory.makeLoginView()
				.navigationDestination(for: AuthRoute.self) { route in
					switch route {
					case .register:
						factory.makeRegisterView()
					case .forgotPassword:
						factory.makeForgotPasswordView()
					default:
						EmptyView()
					}
				}
		}
	}
}
