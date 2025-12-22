import ChatData
import ChatDomain
import ChatPresentation
import CoreDomain
import SwiftUI

public struct ChatDI {
	private let router: ChatRouter
	private let repository: ChatRepositoryProtocol
	private let notificationService: NotificationServiceProtocol
	private let logger: LoggerProtocol

	public init(
		repository: ChatRepositoryProtocol,
		notificationService: NotificationServiceProtocol,
		logger: LoggerProtocol
	) {
		self.repository = repository
		self.notificationService = notificationService
		self.logger = logger
		self.router = ChatRouter(logger: logger)
	}

	@MainActor
	public func makeChatCoordinatorView() -> some View {
		let getChatListUseCase = GetChatListUseCase(repository: repository)
		let getChatDetailUseCase = GetChatDetailUseCase(repository: repository)

		let factory = ChatFactory(
			router: router,
			notificationService: notificationService,
			getChatListUseCase: getChatListUseCase,
			getChatDetailUseCase: getChatDetailUseCase
		)

		return ChatCoordinatorView(router: router, factory: factory)
	}
}
