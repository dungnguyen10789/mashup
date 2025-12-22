import Foundation
import CoreDomain

final class LocalizeBundle: Bundle, @unchecked Sendable {
	override func localizedString(
		forKey key: String,
		value: String?,
		table tableName: String?
	) -> String {
		let lang =
		UserDefaults.standard.string(forKey: "AppLanguageCode")
		?? DEFAULT_LANGUAGE.rawValue
		
		if let path = Bundle.main.path(forResource: lang, ofType: "lproj"),
		   let bundle = Bundle(path: path) {
			return bundle.localizedString(
				forKey: key,
				value: value,
				table: tableName
			)
		}
		
		return super.localizedString(
			forKey: key,
			value: value,
			table: tableName
		)
	}
}
