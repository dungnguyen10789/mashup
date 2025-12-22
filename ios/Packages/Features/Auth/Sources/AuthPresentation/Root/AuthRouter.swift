import SwiftUI
import CoreDomain
import CoreUI

public enum AuthRoute: Hashable {
	case login
	case register
	case forgotPassword
}

public class AuthRouter: RouterProtocol {
	public typealias Route = AuthRoute
	
	private var logger: LoggerProtocol
	
	@Published public var path = NavigationPath()
	
	public init(logger: LoggerProtocol) {
		self.logger = logger
	}
}
