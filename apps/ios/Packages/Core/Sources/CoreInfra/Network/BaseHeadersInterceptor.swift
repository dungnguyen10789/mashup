import CoreDomain
import Foundation
import UIKit

/// Lightweight builder responsible for attaching app-wide default headers
/// to every outgoing `URLRequest`.
///
/// This is the migration of the legacy `BaseHeadersInterceptor` into the new
/// CoreInfra networking layer. It is intentionally independent from Alamofire
/// so it can be reused by any HTTP client implementation.
public struct RequestContext {
    /// Currently selected UI language (used for `Accept-Language`).
    public let locale: SupportedLanguage?
    /// Optional identifier of the current user (used for `X-User-ID`).
    public let userId: String?

    public init(locale: SupportedLanguage?, userId: String?) {
        self.locale = locale
        self.userId = userId
    }
}

/// Default headers builder used by `NetworkService` and `PublicNetworkService`.
///
/// It adds the following headers:
/// - `X-Request-ID`: unique UUID per request
/// - `User-Agent`: app + device info
/// - `Accept-Language`: current app language code
/// - `X-Device-ID`: device identifierForVendor (if available)
/// - `X-User-ID`: current user id (if provided by the context)
/// - `Content-Type`: `application/json` by default
public final class BaseHeadersInterceptor {
    private let idfvString = UIDevice.current.identifierForVendor?.uuidString

    /// Closure that provides the request-scoped context (language, user id).
    private let getContext: () -> RequestContext

    public init(getContext: @escaping () -> RequestContext) {
        self.getContext = getContext
    }

    // MARK: - User-Agent

    /// Builds a descriptive `User-Agent` string including app, device, and OS info.
    private func buildUserAgent() -> String {
        let info = Bundle.main.infoDictionary
		let appName = info?["CFBundleDisplayName"] as? String ?? "Mashup"
        let appVersion = info?["CFBundleShortVersionString"] as? String ?? "Unknown"
        let build = info?["CFBundleVersion"] as? String ?? "Unknown"
        let device = UIDevice.current
        let osVersion = device.systemVersion
        let model = device.model

        return "\(appName)/\(appVersion) (\(model); iOS \(osVersion); Build \(build))"
    }

    // MARK: - Public API

    /// Mutates the given request to include all default headers.
    public func intercept(request: inout URLRequest) {
        let context = getContext()

        // X-Request-ID (make a new id for each request)
        request.setValue(UUID().uuidString, forHTTPHeaderField: "X-Request-ID")

        // User-Agent
        request.setValue(buildUserAgent(), forHTTPHeaderField: "User-Agent")

        // Accept-Language (from LocalizationService)
        let languageCode = (context.locale ?? DEFAULT_LANGUAGE).id
        request.setValue(languageCode, forHTTPHeaderField: "Accept-Language")

        // X-Device-ID
        if let deviceID = idfvString {
            request.setValue(deviceID, forHTTPHeaderField: "X-Device-ID")
        }

        // X-User-ID
        if let userID = context.userId {
            request.setValue(userID, forHTTPHeaderField: "X-User-ID")
        }

        // Content-Type (default)
        if request.value(forHTTPHeaderField: "Content-Type") == nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
    }
}
