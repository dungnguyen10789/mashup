import CoreDomain
import Foundation
import UserDomain

public class UserRepositoryImpl: UserRepositoryProtocol {
	private let network: NetworkServiceProtocol
	private let localDataSource: UserLocalDataSource
	private let sessionService: UserSessionServiceProtocol

	public init(
		network: NetworkServiceProtocol,
		localDataSource: UserLocalDataSource,
		sessionService: UserSessionServiceProtocol
	) {
		self.network = network
		self.localDataSource = localDataSource
		self.sessionService = sessionService
	}

	public func fetchAndSyncUserProfile() async throws -> UserEntity {
		let response: UserDTO = try await network.request(
			"/users/me",
			method: .get,
			parameters: nil
		)

		let entity = response.toEntity()
		await localDataSource.saveUser(entity)
		sessionService.update(with: entity.id)
		return entity
	}
	
	public func loadStoredUserProfile() async -> UserEntity? {
		await localDataSource.loadUser()
	}

	public func getUserProfileById(id: String) async throws -> UserEntity {
		let response: UserDTO = try await network.request(
			"/users/\(id)",
			method: .get,
			parameters: nil
		)
		return response.toEntity()
	}
}
