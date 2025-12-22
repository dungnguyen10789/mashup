import CoreDomain
import Foundation

public class GetMyProfileUseCase: UseCase {
	public typealias Input = EmptyInput
	public typealias Output = UserEntity
	
	private let repository: UserRepositoryProtocol
	
	public init(repository: UserRepositoryProtocol) {
		self.repository = repository
	}
	
	/// Fetches the latest profile from BE and synchronizes it to local storage.
	public func execute(_ input: Input) async throws -> Output {
		try await repository.fetchAndSyncUserProfile()
	}
}
