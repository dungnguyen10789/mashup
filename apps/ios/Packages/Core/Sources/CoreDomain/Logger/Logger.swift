import Foundation

/// High-level categories used to group log messages.
public enum LogCategory: String {
	case network
	case deeplink
	case localization
	case keychain
	case notification
	case security
	case ui
	case app
	case chat
	case user
	case auth
}

/// Log severity levels used to distinguish message importance.
public enum LogSeverity: String {
	case debug
	case info
	case warning
	case error
}

/// Abstraction over logging so that domain and infra code do not
/// depend on any specific logging implementation.
public protocol LoggerProtocol {
	/// Returns a new logger instance bound to a fixed category.
	func scoped(category: LogCategory) -> LoggerProtocol

	/// Logs a debug-level message.
	func debug(_ message: @autoclosure () -> String)

	/// Logs an informational message.
	func info(_ message: @autoclosure () -> String)

	/// Logs a warning message.
	func warn(_ message: @autoclosure () -> String)

	/// Logs an error message, optionally with an error payload.
	func error(_ message: @autoclosure () -> String, error: String?)
}
