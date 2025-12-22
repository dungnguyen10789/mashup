import CoreDomain
import Foundation
import UserDomain

/// In-memory implementation of `UserSessionServiceProtocol`.
///
/// It keeps only lightweight session information (currently the user id)
/// and listens to `.didUnauthorized` notifications to clear the session
/// when the auth state is reset (e.g. logout, token refresh failure).
public final class UserSessionService: UserSessionServiceProtocol {
    private let lock = NSLock()
    private var _currentUserId: String?

    private var unauthorizedObserver: NSObjectProtocol?

    public init() {
        unauthorizedObserver = NotificationCenter.default.addObserver(
            forName: .didUnauthorized,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.clear()
        }
    }

    deinit {
        if let unauthorizedObserver {
            NotificationCenter.default.removeObserver(unauthorizedObserver)
        }
    }

    public var currentUserId: String? {
        lock.lock(); defer { lock.unlock() }
        return _currentUserId
    }

    public func update(with id: String) {
        lock.lock(); defer { lock.unlock() }
        _currentUserId = id
    }

    public func clear() {
        lock.lock(); defer { lock.unlock() }
        _currentUserId = nil
    }
}
