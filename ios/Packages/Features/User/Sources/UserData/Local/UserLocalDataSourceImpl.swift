import CoreDomain
import Foundation
import SwiftData
import UserDomain

/// SwiftData-backed implementation of `UserLocalDataSource`.
///
/// It owns its own `ModelContainer` / `ModelContext` so the rest of the
/// architecture does not need to know about SwiftData. It also listens for
/// `.didUnauthorized` notifications to automatically clear the cached user
/// when the session is invalidated (e.g. logout).
@available(iOS 17, *)
@MainActor
public final class UserLocalDataSourceImpl: UserLocalDataSource {
    private let container: ModelContainer
    private let context: ModelContext

    private var unauthorizedObserver: NSObjectProtocol?

    public init() {
        // Initialize a persistent container for the AuthUserSchema model.
        do {
            container = try ModelContainer(for: AuthUserSchema.self)
        } catch {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            container = try! ModelContainer(for: AuthUserSchema.self, configurations: config)
        }
        context = ModelContext(container)

        // Clear the cached user whenever the session becomes unauthorized.
        unauthorizedObserver = NotificationCenter.default.addObserver(
            forName: .didUnauthorized,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { await self.deleteUser() }
        }
    }

    deinit {
        if let unauthorizedObserver {
            NotificationCenter.default.removeObserver(unauthorizedObserver)
        }
    }

    public func saveUser(_ user: UserEntity) async {
        // Remove any existing records so we only keep a single profile.
        let existing = try? context.fetch(FetchDescriptor<AuthUserSchema>())
        existing?.forEach { context.delete($0) }

        let schema = AuthUserSchema(from: user)
        context.insert(schema)
        try? context.save()
    }

    public func loadUser() async -> UserEntity? {
        let users = try? context.fetch(FetchDescriptor<AuthUserSchema>())
        guard let schema = users?.first else { return nil }
        return UserEntity(from: schema)
    }

    public func deleteUser() async {
        let users = try? context.fetch(FetchDescriptor<AuthUserSchema>())
        users?.forEach { context.delete($0) }
        try? context.save()
    }
}
