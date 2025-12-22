import CoreDomain
import CoreUI
import SwiftUI

public enum UserRoute: Hashable {
	case editProfile
}

public class UserRouter: RouterProtocol {
	public typealias Route = UserRoute

	private let logger: LoggerProtocol

	@Published public var path = NavigationPath()

	public init(logger: LoggerProtocol) {
		self.logger = logger
	}
}
