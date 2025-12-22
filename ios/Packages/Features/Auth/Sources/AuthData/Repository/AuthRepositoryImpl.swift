import AuthDomain
import CoreDomain
import Foundation

public class AuthRepositoryImpl: AuthRepositoryProtocol {
	private let network: NetworkServiceProtocol
	private let storage: TokenStorageProtocol

	public init(network: NetworkServiceProtocol, storage: TokenStorageProtocol) {
		self.network = network
		self.storage = storage
	}

	public func login(username: String, password: String) async throws
		-> TokensEntity
	{
		let response: TokensDTO = try await network.request(
			"/auth/login",
			method: .post,
			parameters: ["username": username, "password": password]
		)

		await storage.save(
			accessToken: response.accessToken,
			refreshToken: response.refreshToken
		)
		
		NotificationCenter.default.post(name: .didAuthorized, object: nil)

		return response.toEntity()
	}

	public func logout() async throws -> Bool {
		let response: Bool = try await network.request(
			"/auth/logout",
			method: .post,
			parameters: nil
		)

		await storage.clear()
		
		NotificationCenter.default.post(name: .didUnauthorized, object: nil)
		
		return response
	}
}
