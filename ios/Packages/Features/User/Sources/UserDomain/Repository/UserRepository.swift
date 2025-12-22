public protocol UserRepositoryProtocol {
	/// Performs a remote fetch of the current user profile and synchronizes
	/// it into the local store.
	func fetchAndSyncUserProfile() async throws -> UserEntity

	/// Returns the last stored user profile from the local store, if any.
	func loadStoredUserProfile() async -> UserEntity?

	/// Fetches a user profile by id from the remote API.
	func getUserProfileById(id: String) async throws -> UserEntity
}
