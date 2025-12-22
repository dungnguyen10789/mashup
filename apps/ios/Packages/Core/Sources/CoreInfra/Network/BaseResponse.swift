import Foundation

/// Generic wrapper matching the backend's standard API response envelope.
public struct BaseResponse<T: Decodable>: Decodable {
	/// HTTP status code echoed by the backend.
	public let statusCode: Int
	/// Human-readable message describing the outcome.
	public let message: String
	/// Optional payload containing the actual data for the request.
	public let data: T?
	/// Optional backend-specific error code or description.
	public let error: String?
	/// Timestamp at which the backend processed the request.
	public let timestamp: String
	/// Request path on the backend that was invoked.
	public let path: String
}

public struct EmptyResponse: Decodable {}
