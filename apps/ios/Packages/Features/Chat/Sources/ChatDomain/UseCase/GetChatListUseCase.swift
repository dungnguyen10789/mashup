import Foundation
import CoreDomain

public class GetChatListUseCase: UseCase {
	public typealias Input = EmptyInput
	public typealias Output = [ChatItemEntity]
	
	private let repository: ChatRepositoryProtocol
	
	public init(repository: ChatRepositoryProtocol) {
		self.repository = repository
	}
	
	public func execute(_ input: Input) async throws -> Output {
		try await repository.getChatList()
	}
}
