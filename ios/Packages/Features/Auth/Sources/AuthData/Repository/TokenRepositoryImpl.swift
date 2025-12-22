import AuthDomain
import CoreDomain
import Foundation

enum TokenError: Error {
	case noRefreshToken
}

public class TokenRepositoryImpl: TokenRepositoryProtocol {
	private let network: NetworkServiceProtocol
	private let storage: TokenStorageProtocol
	
	public init(network: NetworkServiceProtocol, storage: TokenStorageProtocol) {
		self.network = network
		self.storage = storage
	}
	
	public func refreshToken() async throws -> TokensEntity {
		do {
			let refreshToken = await storage.getRefreshToken()
			
			guard let refreshToken = refreshToken else {
				throw TokenError.noRefreshToken
			}
			
			let data: TokensDTO = try await network.request(
				"/auth/refresh-token",
				method: .post,
				parameters: ["refreshToken": refreshToken],
				
			)
			await storage.save(
				accessToken: data.accessToken,
				refreshToken: data.refreshToken
			)
			
			return data.toEntity()
		} catch {
			let errorMessage = "Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại."
			NotificationCenter.default.post(name: .didUnauthorized, object: errorMessage)
			await storage.clear()
			throw error
		}
	}
}
