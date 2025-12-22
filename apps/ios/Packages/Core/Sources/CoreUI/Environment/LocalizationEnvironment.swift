import SwiftUI
import CoreDomain

/// Environment key used to inject a `LocalizationServiceProtocol` implementation
/// into the SwiftUI view hierarchy.
struct LocalizationServiceKey: EnvironmentKey {
	static let defaultValue: LocalizationServiceProtocol? = nil
}

public extension EnvironmentValues {
	/// Accessor for the shared localization service.
	var localizationService: LocalizationServiceProtocol? {
		get { self[LocalizationServiceKey.self] }
		set { self[LocalizationServiceKey.self] = newValue }
	}
}
