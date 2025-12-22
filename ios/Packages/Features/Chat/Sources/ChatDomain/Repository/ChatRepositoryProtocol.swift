import Foundation

public protocol ChatRepositoryProtocol {
	func getChatList() async throws -> [ChatItemEntity]
	func getChatDetail(id: String) async throws -> ChatDetailEntity
}
