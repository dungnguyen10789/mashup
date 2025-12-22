import CoreDomain
import Foundation

public class GetUserProfileUseCase: UseCase {
	public typealias Input = String
	public typealias Output = UserEntity

	private let repository: UserRepositoryProtocol

	public init(repository: UserRepositoryProtocol) {
		self.repository = repository
	}

	public func execute(_ input: Input) async throws -> Output {
		try await repository.getUserProfileById(id: input)
	}
}
