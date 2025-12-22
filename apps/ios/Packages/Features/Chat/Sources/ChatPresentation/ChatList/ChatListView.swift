import CoreDomain
import SwiftUI

public struct ChatListView: View {
	@StateObject var vm: ChatListViewModel

	private let router: ChatRouter
	private let notificationService: NotificationServiceProtocol

	public init(
		notificationService: NotificationServiceProtocol,
		vm: ChatListViewModel,
		router: ChatRouter,
	) {
		self.notificationService = notificationService
		_vm = StateObject(wrappedValue: vm)
		self.router = router
	}

	public var body: some View {
		VStack(spacing: 20) {
			Text("Chat List")
				.font(.largeTitle)
			Button("Schedule Notification") {
				notificationService.scheduleLocalNotification(
					title: "Test",
					body: "Content",
					link: "mashup://chat/group/g111",
					after: 4
				)

			}
		}
		.navigationTitle("Chat List")
	}
}
