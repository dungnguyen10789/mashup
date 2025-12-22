import Foundation
import SwiftData
import UserDomain

/// SwiftData schema used to persist the authenticated user's profile locally.
@available(iOS 17, *)
@Model
public final class AuthUserSchema {
    @Attribute(.unique) public var id: String
    public var createdAt: String
    public var updatedAt: String
    public var username: String
    public var email: String
    public var fullname: String
    public var gender: Int

    public init(from entity: UserEntity) {
        self.id = entity.id
        self.createdAt = entity.createdAt
        self.updatedAt = entity.updatedAt
        self.username = entity.username
        self.email = entity.email
        self.fullname = entity.fullname
        self.gender = entity.gender
    }
}

@available(iOS 17, *)
public extension UserEntity {
    init(from schema: AuthUserSchema) {
        self.init(
            id: schema.id,
            createdAt: schema.createdAt,
            updatedAt: schema.updatedAt,
            username: schema.username,
            email: schema.email,
            fullname: schema.fullname,
            gender: schema.gender
        )
    }
}
