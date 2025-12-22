import Alamofire
import CoreDomain
import Foundation

/// Default authenticated network client used by the app.
///
/// It is configured with an optional `AuthInterceptor` and is responsible
/// for mapping low-level networking errors into the domain-level `CommonError`.
public class NetworkService: NetworkServiceProtocol {
	/// App-wide configuration source (base URL, environment, etc.).
	private let config: AppConfigProtocol
	/// Underlying Alamofire session used to perform requests.
	private let session: Session
	/// Logger used to record HTTP traffic and errors.
	private let logger: LoggerProtocol
	/// Builder responsible for attaching default HTTP headers.
	private let baseHeadersInterceptor: BaseHeadersInterceptor

	/// Creates a new authenticated network service.
	/// - Parameters:
	///   - config: Provides base URL and environment flags.
	///   - interceptor: Optional request interceptor (e.g. `AuthInterceptor`).
	///   - baseHeadersInterceptor: Builder used to attach default headers.
	///   - logger: Logger used for network diagnostics.
	public init(
		config: AppConfigProtocol,
		interceptor: RequestInterceptor? = nil,
		baseHeadersInterceptor: BaseHeadersInterceptor,
		logger: LoggerProtocol
	) {
		self.config = config
		self.baseHeadersInterceptor = baseHeadersInterceptor

		let configuration = URLSessionConfiguration.default
		configuration.timeoutIntervalForRequest = 30

		self.session = Session(
			configuration: configuration,
			interceptor: interceptor
		)

		self.logger = logger
	}

	/// Public API defined by `NetworkServiceProtocol`.
	/// Delegates to the internal `performRequest` helper.
	public func request<T: Decodable>(
		_ route: String,
		method: HTTPMethodType = .get,
		parameters: NetworkParameters? = nil
	) async throws -> T {
		try await performRequest(
			route: route,
			method: method,
			parameters: parameters
		)
	}

	// MARK: - Private

	/// Internal implementation of the network call.
	///
	/// Responsible for:
	/// - Building the full URL
	/// - Executing the Alamofire request
	/// - Decoding `BaseResponse<T>` and returning the `data` payload
	/// - Mapping low-level errors into `CommonError`
	private func performRequest<T: Decodable>(
		route: String,
		method: HTTPMethodType,
		parameters: NetworkParameters?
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
			request.httpMethod = toAlamofire(method).rawValue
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
				"[NetworkService] \(method.rawValue) \(route) failed",
				error: String(describing: commonError)
			)
			throw commonError
		}
	}
}
