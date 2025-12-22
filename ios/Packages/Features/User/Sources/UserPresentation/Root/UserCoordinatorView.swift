import AuthDomain
import CoreDomain
import SwiftUI
import UserDomain
import CoreUI

public struct UserCoordinatorView: View {
	@StateObject private var router: UserRouter

	private let factory: UserFactoryProtocol

	public init(router: UserRouter, factory: UserFactoryProtocol) {
		_router = StateObject(wrappedValue: router)
		self.factory = factory
	}

	public var body: some View {
		NavigationStack(path: $router.path) {
			factory.makeProfileView()
				.navigationDestination(for: UserRoute.self) { route in
					switch route {
					case .editProfile:
						Text("Edit Profile")
					}
				}
		}
	}
}
