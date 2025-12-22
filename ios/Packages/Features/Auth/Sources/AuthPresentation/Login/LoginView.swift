import CoreDomain
import SwiftUI

public struct LoginView: View {
	@ObservedObject var router: AuthRouter
	@StateObject var vm: LoginViewModel

	public init(
		router: AuthRouter,
		vm: LoginViewModel
	) {
		self.router = router
		_vm = StateObject(wrappedValue: vm)
	}

	public var body: some View {
		VStack(spacing: 20) {
			Text("Login Screen")
				.font(.largeTitle)

			Button("Go to Register") {
				router.push(.register)
			}

			Button("Test noti") {
				vm.testNoti()
			}

			if vm.isLoading {
				ProgressView()
			}

			Button("Login") {
				vm.login()
			}

			if let message = vm.errorMessage {
				Text(message)
					.font(.headline)
					.tint(.red)
			}
		}
		.navigationTitle("Login")
	}
}
