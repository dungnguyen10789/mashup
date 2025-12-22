import Alamofire
import CoreDomain
import Foundation

/// Lightweight unauthenticated network client.
///
/// Typically used for endpoints that do not require an access token
/// such as login, registration, or token refresh.
public class PublicNetworkService: NetworkServiceProtocol {
	/// Underlying Alamofire session used to perform public requests.
	private let session: Alamofire.Session
	/// Configuration used to compute the full base URL.
	private let config: AppConfigProtocol
	/// Logger used for diagnostics of public endpoints.
	private let logger: LoggerProtocol
	/// Builder responsible for attaching default HTTP headers.
	private let baseHeadersInterceptor: BaseHeadersInterceptor

	/// Creates a new public (unauthenticated) network service.
	/// - Parameters:
	///   - config: Provides base URL and environment flags.
	///   - baseHeadersInterceptor: Builder used to attach default headers.
	///   - logger: Logger used for network diagnostics.
	public init(
		config: AppConfigProtocol,
		baseHeadersInterceptor: BaseHeadersInterceptor,
		logger: LoggerProtocol
	) {
		self.config = config
		self.logger = logger
		self.baseHeadersInterceptor = baseHeadersInterceptor
		self.session = Alamofire.Session.default
	}

	/// Public API defined by `NetworkServiceProtocol`.
	/// Delegates to the internal `performRequest` helper.
	public func request<T: Decodable>(
		_ route: String,
		method: HTTPMethodType,
		parameters: NetworkParameters?
	) async throws -> T {
		try await performRequest(
			route: route,
			method: toAlamofire(method),
			parameters: parameters
		)
	}

	// MARK: - Private

	/// Internal implementation of the public network call.
	/// Mirrors `NetworkService` but uses a different Alamofire session
	/// and does not attach any authentication interceptor.
	private func performRequest<T: Decodable>(
		route: String,
		method: HTTPMethod,
		parameters: Parameters?
	) async throws -> T {
		let urlString = config.baseURL + route
		guard let url = URL(string: urlString) else {
			throw CommonError.unknown(message: "Invalid URL: \(urlString)")
		}

		#if DEBUG
			let start = DispatchTime.now()
		#endif

		do {
			var request = URLRequest(url: url)
			request.httpMethod = method.rawValue
			request = try JSONEncoding.default.encode(request, with: parameters)
			baseHeadersInterceptor.intercept(request: &request)

			let response = try await session.request(request)
				.validate()
				.serializingDecodable(BaseResponse<T>.self)
				.value

			#if DEBUG
				let end = DispatchTime.now()
				let nanoTime = end.uptimeNanoseconds - start.uptimeNanoseconds
				let executedInMs = Double(nanoTime) / 1_000_000
			#endif

			if let data = response.data {
				logger.info(
					"\(method.rawValue) [\(executedInMs)] -> \(route) -> \(response.statusCode): \(data)"
				)
				return data
			} else {
				logger.error(
					"\(method.rawValue) [\(executedInMs)] -> \(route) -> \(response.statusCode)",
					error: response.error
				)

				throw CommonError.server(
					statusCode: response.statusCode,
					message: response.message,
					code: response.error
				)
			}
		} catch {
			let commonError = NetworkErrorMapper.map(error)
			logger.error(
				"[PublicNetworkService] \(method.rawValue) \(route) failed",
				error: String(describing: commonError)
			)
			throw commonError
		}
	}
}
