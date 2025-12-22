import Foundation
import CoreDomain

public struct LoginUseCase: UseCase {
	public typealias Input = (username: String, password: String)
	public typealias Output = TokensEntity
	
	private let repository: AuthRepositoryProtocol
	
	public init(repository: AuthRepositoryProtocol) {
		self.repository = repository
	}
	
	public func execute(_ input: Input) async throws -> Output {
		try await repository.login(
			username: input.username,
			password: input.password
		)
	}
}
