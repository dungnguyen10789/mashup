import CoreDomain
import Foundation
import Security

struct JWTPayload: Codable {
	let userId: String?
	let username: String?
	let iat: Int?
	let exp: Int?
}

enum JWTError: Error {
	case invalidToken
	case decodeError
}

public actor KeychainTokenStorage: TokenStorageProtocol {

	private var cachedAccessToken: String?
	private var cachedRefreshToken: String?

	private let serviceId = Bundle.main.bundleIdentifier ?? "vn.dna.mashup"
	private let accessKey = "kc_access_token"
	private let refreshKey = "kc_refresh_token"

	public init() {}

	public func loadFromKeychain() async -> (
		accessToken: String?, refreshToken: String?, status: TokenStatus
	) {
		let access = readFromKeychain(for: accessKey)
		let refresh = readFromKeychain(for: refreshKey)

		let refreshStatus = checkTokenStatus(refresh)
		let accessStatus = checkTokenStatus(access)

		if refreshStatus == .isExpired {
			await clear()
			return (nil, nil, .isExpired)
		}

		// Save tokens to RAM for quick access
		self.cachedAccessToken = access
		self.cachedRefreshToken = refresh


		if refreshStatus == .needsRefresh || accessStatus == .needsRefresh
			|| accessStatus == .isExpired
		{
			return (access, refresh, .needsRefresh)
		}

		return (access, refresh, .isValid)
	}

	public func getAccessToken() async -> String? {
		return cachedAccessToken
	}

	public func getRefreshToken() async -> String? {
		return cachedRefreshToken
	}
	// MARK: - Core Methods

	public func save(accessToken: String, refreshToken: String) async {
		self.cachedAccessToken = accessToken
		self.cachedRefreshToken = refreshToken

		if let accessData = accessToken.data(using: .utf8) {
			saveToKeychain(accessData, for: accessKey)
		}
		if let refreshData = refreshToken.data(using: .utf8) {
			saveToKeychain(refreshData, for: refreshKey)
		}
	}

	public func clear() async {
		cachedAccessToken = nil
		cachedRefreshToken = nil

		removeFromKeychain(for: accessKey)
		removeFromKeychain(for: refreshKey)
	}
}

extension KeychainTokenStorage {
	// MARK: - JWT Helpers

	private func decodeJWT(_ token: String) throws -> JWTPayload {
		let segments = token.components(separatedBy: ".")
		guard segments.count > 1 else { throw JWTError.invalidToken }

		let payloadSegment = segments[1]
		var base64 =
			payloadSegment
			.replacingOccurrences(of: "-", with: "+")
			.replacingOccurrences(of: "_", with: "/")

		// Add padding if necessary
		let remainder = base64.count % 4
		if remainder > 0 {
			base64.append(String(repeating: "=", count: 4 - remainder))
		}

		guard let data = Data(base64Encoded: base64) else {
			throw JWTError.decodeError
		}

		return try JSONDecoder().decode(JWTPayload.self, from: data)
	}

	private func checkTokenStatus(_ token: String?) -> TokenStatus {
		guard let token = token else { return .isExpired }

		guard let payload = try? decodeJWT(token), let exp = payload.exp else {
			return .isExpired
		}
		let now = Date().timeIntervalSince1970
		if Double(exp) - now < 300 {
			return .needsRefresh
		}
		return .isValid
	}

	public func checkTokensStatus() async -> TokenStatus {
		let accessStatus = checkTokenStatus(cachedAccessToken)
		let refreshStatus = checkTokenStatus(cachedRefreshToken)

		if refreshStatus != .isValid {
			return refreshStatus
		}

		if accessStatus == .isValid { return .isValid }
		return .needsRefresh
	}
}

extension KeychainTokenStorage {
	// MARK: - Keychain Helpers

	private func saveToKeychain(_ data: Data, for key: String) {
		let query: [CFString: Any] = [
			kSecClass: kSecClassGenericPassword,
			kSecAttrService: serviceId,
			kSecAttrAccount: key,
			kSecValueData: data,
			kSecAttrAccessible: kSecAttrAccessibleAfterFirstUnlock,  // Cho phép đọc khi app ở background
		]

		// Xóa cũ trước khi thêm mới để tránh lỗi trùng lặp (Duplicate Item)
		SecItemDelete(query as CFDictionary)
		SecItemAdd(query as CFDictionary, nil)
	}

	private func removeFromKeychain(for key: String) {
		let query: [CFString: Any] = [
			kSecClass: kSecClassGenericPassword,
			kSecAttrService: serviceId,
			kSecAttrAccount: key,
		]
		SecItemDelete(query as CFDictionary)
	}

	private func readFromKeychain(for key: String) -> String? {
		let query: [CFString: Any] = [
			kSecClass: kSecClassGenericPassword,
			kSecAttrService: serviceId,
			kSecAttrAccount: key,
			kSecReturnData: true,
			kSecMatchLimit: kSecMatchLimitOne,
		]

		var result: AnyObject?
		let status = SecItemCopyMatching(query as CFDictionary, &result)

		if status == errSecSuccess, let data = result as? Data {
			return String(data: data, encoding: .utf8)
		}
		return nil
	}
}
