import Foundation

/// Abstraction for accessing the current authenticated user session.
///
/// This lives in UserDomain so that multiple domains (Auth, Chat, etc.)
/// can depend on it without knowing about the underlying persistence
/// technology (SwiftData, UserDefaults, etc.).
public protocol UserSessionServiceProtocol {
    /// Last known authenticated user identifier, if any.
    var currentUserId: String? { get }

    /// Updates the in-memory session from a freshly fetched user entity.
    func update(with id: String)

    /// Clears any cached session information (e.g. on logout).
    func clear()
}
