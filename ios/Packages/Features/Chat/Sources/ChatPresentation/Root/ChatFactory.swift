import ChatDomain
import CoreDomain
import SwiftUI

@MainActor
public protocol ChatFactoryProtocol {
	func makeChatListView() -> ChatListView
	func makeChatDetailView(id: String, type: ChatType) -> ChatDetailView
}

public struct ChatFactory: ChatFactoryProtocol {
	private let router: ChatRouter
	private let notificationService: NotificationServiceProtocol
	private let getChatListUseCase: GetChatListUseCase
	private let getChatDetailUseCase: GetChatDetailUseCase

	public init(
		router: ChatRouter,
		notificationService: NotificationServiceProtocol,
		getChatListUseCase: GetChatListUseCase,
		getChatDetailUseCase: GetChatDetailUseCase
	) {
		self.router = router
		self.notificationService = notificationService
		self.getChatListUseCase = getChatListUseCase
		self.getChatDetailUseCase = getChatDetailUseCase
	}

	public func makeChatListView() -> ChatListView {
		let vm = ChatListViewModel(useCase: getChatListUseCase)
		return ChatListView(
			notificationService: notificationService,
			vm: vm,
			router: router,
		)
	}

	public func makeChatDetailView(id: String, type: ChatType) -> ChatDetailView
	{
		return ChatDetailView(
			id: id,
			type: type
		)
	}
}
