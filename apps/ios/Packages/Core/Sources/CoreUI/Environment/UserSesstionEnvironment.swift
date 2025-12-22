import SwiftUI
import CoreDomain

private struct UserSessionServiceKey: EnvironmentKey {
	static let defaultValue: UserSessionServiceProtocol? = nil
}

public extension EnvironmentValues {
	var userSessionService: UserSessionServiceProtocol? {
		get { self[UserSessionServiceKey.self] }
		set { self[UserSessionServiceKey.self] = newValue }
	}
}
