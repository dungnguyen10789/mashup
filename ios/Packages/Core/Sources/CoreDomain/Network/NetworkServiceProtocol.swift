import Foundation

/// Lightweight HTTP method abstraction so CoreDomain does not depend on Alamofire.
public enum HTTPMethodType: String {
	case get = "GET"
	case post = "POST"
	case put = "PUT"
	case delete = "DELETE"
	case patch = "PATCH"
}

/// Alias for request parameters at the domain level.
public typealias NetworkParameters = [String: Any]

/// Abstraction over an HTTP client used by repositories and data sources.
///
/// Implementations live in CoreInfra (`NetworkService`, `PublicNetworkService`).
public protocol NetworkServiceProtocol {
	/// Executes a request against the configured base URL.
	/// - Parameters:
	///   - route: Relative path to append to the base URL (e.g. "/auth/login").
	///   - method: HTTP method to use.
	///   - parameters: Optional parameters encoded as JSON.
	func request<T: Decodable>(
		_ route: String,
		method: HTTPMethodType,
		parameters: NetworkParameters?
	) async throws -> T
}
