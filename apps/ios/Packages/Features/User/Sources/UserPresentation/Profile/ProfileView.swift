import SwiftUI

public struct ProfileView: View {
	@StateObject var vm: ProfileViewModel

	public init(vm: ProfileViewModel) {
		_vm = StateObject(wrappedValue: vm)
	}

	public var body: some View {
		VStack(spacing: 20) {
			Text("Profile")
				.font(.largeTitle)

			if let user = vm.user {
				VStack(alignment: .leading, spacing: 8) {
					Text(user.fullname)
						.font(.title2)
					Text("@\(user.username)")
						.font(.subheadline)
						.foregroundColor(.secondary)
					Text(user.email)
						.font(.subheadline)
				}
			}

			if vm.isLoading {
				ProgressView()
			}
			Button(
				"logout",
				action: {
					vm.logout()
				}
			)
			
			Button(
				"change language",
				action: {
					vm.updateLanguage()
				}
			)

			if let message = vm.errorMessage {
				Text(message)
					.font(.headline)
					.tint(.red)
			}
		}
		.navigationTitle("Profile")
		.task {
			vm.loadProfile()
		}
	}
}
