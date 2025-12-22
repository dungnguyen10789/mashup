import Combine
import CoreDomain
import CoreUI
import Foundation
import SwiftUI

public enum ChatRoute: Hashable {
	case privateDetail(userId: String)
	case groupDetail(groupId: String)
}

public class ChatRouter: ObservableObject, DeepLinkParsable {
	@Published public var path = NavigationPath()
	private var cancellables = Set<AnyCancellable>()

	private let groupPattern = "chat/group/([^/\\?]+)"
	// chat/123
	private let privatePattern = "chat/([^/\\?]+)"

	private let logger: LoggerProtocol

	public init(logger: LoggerProtocol) {
		self.logger = logger

		NotificationCenter.default.publisher(for: .didReceiveDeepLink)
			.compactMap { $0.object as? DeepLinkPayload }
			.receive(on: RunLoop.main)
			.sink { [weak self] payload in
				self?.handle(url: payload.url)
			}
			.store(in: &cancellables)
	}

	public func canHandle(url: URL) -> Bool {
		return url.extractValue(for: groupPattern) != nil
			|| url.extractValue(for: privatePattern) != nil
	}

	public func handle(url: URL) {
		// 1. Kiểm tra Group trước
		if let groupId = url.extractValue(for: groupPattern) {
			logger.debug("DeepLink: open group chat, id: \(groupId)")
			requestShowChatTab()
			navigateTo(.groupDetail(groupId: groupId))
			return
		}

		// 2. Nếu không phải Group, kiểm tra Private
		if let userId = url.extractValue(for: privatePattern) {
			logger.debug("DeepLink: open private chat, id: \(userId)")
			requestShowChatTab()
			navigateTo(.privateDetail(userId: userId))
			return
		}
	}
	
	/// Ask the main tab coordinator to switch to the chat tab so that
	/// deeplink navigation becomes visible to the user.
	private func requestShowChatTab() {
		NotificationCenter.default.post(
			name: .shouldSwitchMainTab,
			object: 0 // Chat tab index
		)
	}

	private func navigateTo(_ route: ChatRoute) {
		// Có thể dọn dẹp path trước khi push mới nếu cần thiết
		// self.path = NavigationPath()
		self.path.append(route)
	}
}
