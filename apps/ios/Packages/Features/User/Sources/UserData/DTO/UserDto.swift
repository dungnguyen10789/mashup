import Foundation
import UserDomain

struct UserDTO: Decodable {
	let id: String
	let createdAt: String
	let updatedAt: String
	let username: String
	let email: String
	let fullname: String
	let gender: Int
	
	func toEntity() -> UserEntity {
		return UserEntity(
			id: id,
			createdAt: createdAt,
			updatedAt: updatedAt,
			username: username,
			email: email,
			fullname: fullname,
			gender: gender
		)
	}
}
