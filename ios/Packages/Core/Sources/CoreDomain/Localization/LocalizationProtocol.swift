import Foundation

/// Abstraction for a service that controls the current application language.
///
/// Domain & presentation layers depend on this protocol instead of the concrete
/// `LocalizationService` implementation in CoreInfra.
public protocol LocalizationServiceProtocol {
	/// Currently selected language, normalized to a `SupportedLanguage` value.
	var currentLanguage: SupportedLanguage? { get }
	/// Updates the current app language.
	func setLanguage(_ code: SupportedLanguage)
}

/// Languages officially supported by the application.
public enum SupportedLanguage: String, CaseIterable, Identifiable {
	case english = "en"
	case vietnamese = "vi"
	
	public var id: String { rawValue }
	
	/// Localized display name for UI purposes.
	public var displayName: String {
		switch self {
		case .english: return "English"
		case .vietnamese: return "Tiếng Việt"
		}
	}
	
	/// Attempts to map a Foundation `Locale` into one of the supported languages.
	static func from(locale: Locale) -> SupportedLanguage? {
		if let code = locale.language.languageCode?.identifier.lowercased() {
			return SupportedLanguage(rawValue: code)
		}
		
		let id = locale.identifier.lowercased()
		if id.hasPrefix("vi") { return .vietnamese }
		if id.hasPrefix("en") { return .english }
		return nil
	}
}

public extension SupportedLanguage {
	/// Normalizes any locale string ("en", "en-GB", "vi-VN", nil...)
	/// into a valid `SupportedLanguage` value.
	static func normalized(from code: String?) -> SupportedLanguage {
		guard let code = code else { return DEFAULT_LANGUAGE }
		if let lang = SupportedLanguage(rawValue: code) {
			return lang
		}
		let lower = code.lowercased()
		if lower.hasPrefix("vi") { return .vietnamese }
		if lower.hasPrefix("en") { return .english }
		return DEFAULT_LANGUAGE
	}
}

/// Default language used when no valid language code can be resolved.
public let DEFAULT_LANGUAGE: SupportedLanguage = .english
