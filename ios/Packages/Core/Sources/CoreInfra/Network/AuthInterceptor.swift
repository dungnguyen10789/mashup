import Alamofire
@preconcurrency import CoreDomain
import Foundation

/// Alamofire `RequestInterceptor` that attaches auth tokens and
/// coordinates token refresh flows in a concurrency-safe way.
final public class AuthInterceptor: RequestInterceptor, Sendable {
	/// Storage abstraction used to read and update access/refresh tokens.
	private let storage: TokenStorageProtocol
	/// @Sendable closure that performs the actual token refresh (e.g. via a repository).
	private let refreshProvider: @Sendable () async throws -> Void

	/// Actor responsible for serializing refresh operations across concurrent requests.
	private let taskManager = RefreshTaskManager()

	/// Endpoints that must not trigger a token refresh.
	private let noRefreshPaths = ["/auth/refresh-token"]

	/// Creates a new `AuthInterceptor`.
	/// - Parameters:
	///   - storage: Token storage used to read/clear access and refresh tokens.
	///   - refreshProvider: Async closure that performs token refresh when needed.
	public init(
		storage: TokenStorageProtocol,
		refreshProvider: @escaping @Sendable () async throws -> Void = {}
	) {
		self.storage = storage
		self.refreshProvider = refreshProvider
	}

	// MARK: - Logic Helper
	/// Returns whether the interceptor should attach an Authorization header
	/// for the given request path.
	private func shouldAttachToken(path: String) -> Bool {
		if path.contains("/auth/logout") { return true }
		if path.contains("/auth/") { return false }
		return true
	}

	/// Mutates the given request to include the provided bearer token.
	private func attackToken(_ request: inout URLRequest, token: String?) {
		if let token = token, !token.isEmpty {
			request.setValue(
				"Bearer \(token)",
				forHTTPHeaderField: "Authorization"
			)
		}
	}

	// MARK: - Adapt
	/// Called by Alamofire to adapt an outgoing request before it is sent.
	public func adapt(
		_ urlRequest: URLRequest,
		for session: Session,
		completion: @escaping (Result<URLRequest, Error>) -> Void
	) {
		guard let urlString = urlRequest.url?.absoluteString else {
			completion(.success(urlRequest))
			return
		}

		var urlRequest = urlRequest

		Task {
			let isNoRefreshPath = noRefreshPaths.contains {
				urlString.contains($0)
			}
			let needsToken = shouldAttachToken(path: urlString)

			if isNoRefreshPath || !needsToken {
				completion(.success(urlRequest))
				return
			}

			let status = await storage.checkTokensStatus()

			if status == .isValid {
				let accessToken = await storage.getAccessToken()
				attackToken(&urlRequest, token: accessToken)
				completion(.success(urlRequest))
				return
			}

			do {
				// Gọi qua Actor để đảm bảo Thread-safety và tránh Deadlock
				try await taskManager.perform(provider: refreshProvider)
				let newAccessToken = await storage.getAccessToken()
				attackToken(&urlRequest, token: newAccessToken)
				completion(.success(urlRequest))
			} catch {
				NotificationCenter.default.post(
					name: .didUnauthorized,
					object: nil
				)
				completion(.failure(error))
			}
		}
	}

	// MARK: - Retry
	/// Called by Alamofire when a request fails, to decide whether it should be retried.
	public func retry(
		_ request: Request,
		for session: Session,
		dueTo error: Error,
		completion: @escaping (RetryResult) -> Void
	) {
		guard let urlString = request.request?.url?.absoluteString else {
			completion(.doNotRetry)
			return
		}

		let isNoRefreshPath = noRefreshPaths.contains { urlString.contains($0) }
		let needsToken = shouldAttachToken(path: urlString)

		if let response = request.task?.response as? HTTPURLResponse,
			response.statusCode == 401,
			!isNoRefreshPath,
			needsToken
		{
			Task {
				do {
					try await taskManager.perform(provider: refreshProvider)
					completion(.retry)
				} catch {
					NotificationCenter.default.post(
						name: .didUnauthorized,
						object: nil
					)
					completion(.doNotRetryWithError(error))
				}
			}
		} else {
			completion(.doNotRetry)
		}
	}
}

// MARK: - Private Task Manager Actor
/// Actor that ensures only one refresh operation is in-flight at a time,
/// and that all waiting requests observe the same refresh result.
private actor RefreshTaskManager {
	private var refreshTask: Task<Void, Error>?

	/// Performs the refresh operation, deduplicating concurrent calls.
	func perform(provider: @escaping @Sendable () async throws -> Void)
		async throws
	{
		// If a refresh is already in progress, await its result instead of starting a new one.
		if let task = refreshTask {
			return try await task.value
		}

		// Create and store a new refresh task.
		let task = Task {
			defer { refreshTask = nil }
			try await provider()
		}

		refreshTask = task
		return try await task.value
	}
}
