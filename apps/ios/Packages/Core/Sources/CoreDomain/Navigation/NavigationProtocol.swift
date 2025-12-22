import Combine
import SwiftUI

/// Base protocol for feature-level routers used with `NavigationStack`.
public protocol RouterProtocol: ObservableObject {
	associatedtype Route: Hashable
	/// The current navigation path driving a `NavigationStack`.
	var path: NavigationPath { get set }
	/// Push a new route onto the navigation stack.
	func push(_ route: Route)
	/// Pop a single route from the navigation stack, if possible.
	func pop()
	/// Reset the navigation stack back to its root.
	func popToRoot()
}

extension RouterProtocol {
	public func push(_ route: Route) {
		path.append(route)
	}

	public func pop() {
		if !path.isEmpty { path.removeLast() }
	}

	public func popToRoot() {
		path = NavigationPath()
	}
}
