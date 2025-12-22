import ChatDomain
import CoreDomain
import SwiftUI

public struct ChatCoordinatorView: View {
	@StateObject private var router: ChatRouter
	
	private let factory: ChatFactoryProtocol
	
	public init( router: ChatRouter, factory: ChatFactoryProtocol) {
		_router = StateObject(wrappedValue: router)
		self.factory = factory
	}
	
	public var body: some View {
		NavigationStack(path: $router.path) {
			factory.makeChatListView()
			.navigationDestination(for: ChatRoute.self) { route in
				switch route {
				case .privateDetail(let userId):
					factory.makeChatDetailView(id: userId, type: .direct)

				case .groupDetail(let groupId):
					factory.makeChatDetailView(id: groupId, type: .group)
				}
			}
		}
	}
}
