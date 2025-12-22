import CoreDomain
import Foundation

public struct LogoutUseCase: UseCase {
	public typealias Input = EmptyInput
	public typealias Output = Bool

	private let repository: AuthRepositoryProtocol

	public init(repository: AuthRepositoryProtocol) {
		self.repository = repository
	}

	public func execute(_ input: Input) async throws -> Output {
		try await repository.logout()
	}
}
