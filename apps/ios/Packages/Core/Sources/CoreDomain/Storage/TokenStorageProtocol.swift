/// High-level status of the current authentication tokens.
public enum TokenStatus {
	/// Tokens are no longer valid and cannot be refreshed.
	case isExpired
	/// Tokens are valid and do not need to be refreshed.
	case isValid
	/// Tokens are valid but close to expiring and should be refreshed soon.
	case needsRefresh
}

/// Abstraction over storage for access/refresh tokens.
///
/// Implemented by `KeychainTokenStorage` in CoreInfra.
public protocol TokenStorageProtocol: AnyObject {
	/// Persist access and refresh tokens.
	func save(accessToken: String, refreshToken: String) async
	/// Retrieve the current access token (may be cached in memory).
	func getAccessToken() async -> String?
	/// Retrieve the current refresh token.
	func getRefreshToken() async -> String?
	/// Clear all stored tokens.
	func clear() async
	/// Inspect token expiry state to determine whether refresh is required.
	func checkTokensStatus() async -> TokenStatus
}
