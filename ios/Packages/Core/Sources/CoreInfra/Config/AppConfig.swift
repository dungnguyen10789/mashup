import Foundation

public protocol AppConfigProtocol {
	var baseURL: String { get }
	var appEnv: String { get }
}

public struct AppConfig: AppConfigProtocol {
	public init() {}
	
	public var appEnv: String {
		guard let env = Bundle.main.object(forInfoDictionaryKey: "APP_ENV") as? String else {
			return "Unknown ENV"
		}
		return env
	}
	
	public var baseURL: String {
		guard let url = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String else {
			return "Unknown BASE_URL"
		}
		// If URL from Info.plist does not include scheme, default to http
		return url.hasPrefix("http") ? url : "http://\(url)"
	}
}
