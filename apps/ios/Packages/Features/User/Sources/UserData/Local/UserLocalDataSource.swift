import Foundation
import UserDomain

/// Abstraction over a local store for the authenticated user's profile.
///
/// This sits in the data layer so the repository can persist user information
/// without exposing SwiftData details to the domain.
public protocol UserLocalDataSource {
    /// Persists or updates the given user profile.
    func saveUser(_ user: UserEntity) async

    /// Loads the currently stored user, if any.
    func loadUser() async -> UserEntity?

    /// Deletes any stored user profile.
    func deleteUser() async
}
