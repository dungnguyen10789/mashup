import AuthDomain
import CoreDomain
import SwiftUI

@MainActor
public class LoginViewModel: ObservableObject {
	@Published var username = "conandk1"
	@Published var password = "Conandk1@"
	@Published var isLoading: Bool = false
	@Published var errorMessage: String?

	private let useCase: LoginUseCase

	private let notificationService: NotificationServiceProtocol

	public init(
		useCase: LoginUseCase,
		notificationService: NotificationServiceProtocol
	) {
		self.useCase = useCase
		self.notificationService = notificationService
	}

	func login() {
		guard !username.isEmpty || !password.isEmpty else { return }

		isLoading = true
		Task {
			defer { isLoading = false }
			do {
				let _ = try await useCase.execute(
					LoginUseCase.Input(username: username, password: password)
				)
				errorMessage = nil
			} catch {
				errorMessage = error.localizedDescription
			}
		}
	}

	func testNoti() {
		notificationService.scheduleLocalNotification(
			title: "Test",
			body: "Content",
			link: "mashup://chat/123",
			after: nil
		)
		notificationService.scheduleLocalNotification(
			title: "Test",
			body: "Content",
			link: "mashup://chat/group/g111",
			after: 4
		)
	}
}
