import Combine
import CoreDomain
import Foundation

public final class LocalizationService: ObservableObject,
	LocalizationServiceProtocol
{
	@Published public var currentLocale: Locale = .current

	private let logger: LoggerProtocol
	private static var didOverrideMainBundle = false

	private let userDefaults: UserDefaults
	private let languageKey = "AppLanguageCode"


	public init(
		logger: LoggerProtocol,
		userDefaults: UserDefaults = .standard
	) {
		self.logger = logger
		self.userDefaults = userDefaults

		if let saved = currentLanguageCode {
			let lang = SupportedLanguage.normalized(from: saved)
			currentLanguageCode = lang.rawValue
			currentLocale = Locale(identifier: lang.rawValue)
		} else {
			let systemCode = Locale.preferredLanguages.first
			let lang = SupportedLanguage.normalized(from: systemCode)
			currentLanguageCode = lang.rawValue
			currentLocale = Locale(identifier: lang.rawValue)
		}

		setupLocalization()
	}


	public var currentLanguageCode: String? {
		get { userDefaults.string(forKey: languageKey) }
		set { userDefaults.set(newValue, forKey: languageKey) }
	}


	private func setupLocalization() {
		guard !Self.didOverrideMainBundle else { return }

		object_setClass(Bundle.main, LocalizeBundle.self)
		Self.didOverrideMainBundle = true

		logger.info(
			"App language set up to \(currentLanguageCode?.debugDescription ?? "nil")"
		)
	}


	public func setLanguage(_ code: SupportedLanguage) {
		currentLanguageCode = code.rawValue
		currentLocale = Locale(identifier: code.rawValue)

		setupLocalization()

		NotificationCenter.default.post(
			name: .languageDidChange,
			object: currentLocale
		)
		logger.info("App language changed to \(code.rawValue)")
	}

	public var currentLanguage: SupportedLanguage? {
		SupportedLanguage.normalized(from: currentLanguageCode)
	}
}
