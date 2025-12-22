import Foundation
import CoreDomain

public class GetChatDetailUseCase: UseCase {
	public typealias Input = String
	public typealias Output = ChatDetailEntity
	
	private let repository: ChatRepositoryProtocol
	
	public init(repository: ChatRepositoryProtocol) {
		self.repository = repository
	}
	
	public func execute(_ input: Input) async throws -> Output {
		try await repository.getChatDetail(id: input)
	}
}
