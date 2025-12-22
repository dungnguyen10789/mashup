import Foundation

/// Common error representation shared across the app layers.
///
/// This type is used to normalize lower-level errors (URLSession, Alamofire,
/// backend responses, decoding failures, etc.) into a small set of categories
/// that can be handled consistently at the domain and presentation layers.
public enum CommonError: Error {
	/// Network-related error coming from the underlying transport
	/// layer (offline, timeout, DNS issues, cancelled, etc.).
	case network(underlying: URLError)

	/// Non-2xx HTTP status code returned by the backend.
	/// `code` can be used to surface backend-specific error identifiers.
	case server(statusCode: Int, message: String, code: String?)

	/// JSON parsing / decoding error.
	case decoding(underlying: Error)

	/// No or expired authorization to perform the requested action.
	case unauthorized(message: String?)

	/// Request was cancelled (often due to user navigation/back actions).
	case cancelled

	/// Any other unclassified error.
	case unknown(message: String?)
}

extension CommonError {
	/// Determines whether this error type is safe to retry from a UX perspective.
	public var isAbleToRetry: Bool {
		switch self {
		case .network(let urlError):
			// By default, allow retry for all network errors except `.cancelled`.
			return urlError.code != .cancelled
		case .server(let statusCode, _, _):
			// Typically, only 5xx errors are considered retryable.
			return (500..<600).contains(statusCode)
		case .decoding:
			return false
		case .unauthorized:
			return false
		case .cancelled:
			return false
		case .unknown:
			return false
		}
	}
}
