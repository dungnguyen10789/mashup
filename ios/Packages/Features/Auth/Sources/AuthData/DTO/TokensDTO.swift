import Foundation
import AuthDomain

public struct TokensDTO: Decodable {
	public let accessToken: String
	public let refreshToken: String
	
	public func toEntity() -> TokensEntity {
		return TokensEntity(
			accessToken: accessToken,
			refreshToken: refreshToken
		)
	}
}
