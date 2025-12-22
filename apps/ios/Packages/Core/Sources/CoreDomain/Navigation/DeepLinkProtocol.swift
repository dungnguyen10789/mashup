import Foundation

/// Normalized payload for a deep link event.
public struct DeepLinkPayload: Sendable {
	/// The URL that was received from the system (universal link, custom scheme, etc.).
	public let url: URL

	public init(url: URL) {
		self.url = url
	}
}

/// Protocol that feature routers can adopt in order to receive and
/// handle deep link URLs broadcast by the `AppState`.
public protocol DeepLinkParsable {
	/// Returns `true` if this router knows how to handle the given URL.
	func canHandle(url: URL) -> Bool
	/// Performs navigation in response to the given URL.
	func handle(url: URL)
}
