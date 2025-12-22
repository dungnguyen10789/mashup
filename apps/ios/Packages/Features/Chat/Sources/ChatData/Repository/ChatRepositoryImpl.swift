import ChatDomain
import CoreDomain
import Foundation

public class ChatRepositoryImpl: ChatRepositoryProtocol {
	private let network: NetworkServiceProtocol

	public init(network: NetworkServiceProtocol) {
		self.network = network
	}

	public func getChatList() async throws -> [ChatItemEntity] {
		// Demo gọi API tới NestJS
		// let data = try await network.request("https://api.yourdomain.com/auth/login", method: .post, parameters: ["email": email])

		// Giả lập sau khi API trả về thành công, ta có token
		try await Task.sleep(nanoseconds: 1 * 1_000_000_000)  // Fake network delay
		return []
	}

	public func getChatDetail(id: String) async throws -> ChatDetailEntity {
		// Demo gọi API tới NestJS
		// let data = try await network.request("https://api.yourdomain.com/auth/login", method: .post, parameters: ["email": email])

		// Giả lập sau khi API trả về thành công, ta có token
		try await Task.sleep(nanoseconds: 1 * 1_000_000_000)  // Fake network delay
		return ChatDetailEntity()
	}
}
