import Foundation

public struct UserEntity: Codable, Sendable, Equatable {
	public let id: String
	public let createdAt: String
	public let updatedAt: String
	public let username: String
	public let email: String
	public let fullname: String
	public let gender: Int
	
	public init(
		id: String,
		createdAt: String,
		updatedAt: String,
		username: String,
		email: String,
		fullname: String,
		gender: Int
	) {
		self.id = id
		self.createdAt = createdAt
		self.updatedAt = updatedAt
		self.username = username
		self.email = email
		self.fullname = fullname
		self.gender = gender
	}
}
