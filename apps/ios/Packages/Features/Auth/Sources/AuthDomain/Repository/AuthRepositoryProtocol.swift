import Foundation

public protocol AuthRepositoryProtocol {
	func login(username: String, password: String) async throws -> TokensEntity
	
	func logout() async throws -> Bool
}
