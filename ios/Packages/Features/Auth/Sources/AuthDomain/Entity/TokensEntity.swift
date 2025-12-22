import Foundation

public struct TokensEntity: Codable, Sendable, Equatable {
	public let accessToken: String
	public let refreshToken: String
	
	public init(
		accessToken: String,
		refreshToken: String,
	) {
		self.accessToken = accessToken
		self.refreshToken = refreshToken
	}
}
