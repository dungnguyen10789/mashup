import CoreDomain
import Foundation

/// Simple console-based logger implementation for development/debug builds.
public struct Logger: LoggerProtocol {
	/// Optional category that will be prefixed on every log line.
	private let fixedCategory: LogCategory?

	public init(category: LogCategory? = nil) {
		self.fixedCategory = category
	}

	/// Returns a new `Logger` instance bound to the given category.
	public func scoped(category: LogCategory) -> LoggerProtocol {
		return Logger(category: category)
	}

	/// Emoji marker used to visually distinguish log severity in the console.
	private func color(for severity: LogSeverity) -> String {
		switch severity {
		case .debug: return "🟤"
		case .info: return "🟢"
		case .warning: return "🟡"
		case .error: return "🔴"
		}
	}
	public func debug(_ message: @autoclosure () -> String) {
		self.log(message(), severity: .debug)
	}

	public func info(_ message: @autoclosure () -> String) {
		self.log(message(), severity: .info)
	}

	public func warn(_ message: @autoclosure () -> String) {
		self.log(
			message(),
			severity: .warning
		)
	}

	public func error(
		_ message: @autoclosure () -> String,
		error: String? = nil
	) {
		self.log(message(), severity: .error, error: error)
	}

	private func log(
		_ message: @autoclosure () -> String,
		severity: LogSeverity = .debug,
		error: String? = nil
	) {
		#if DEBUG
			let ts = Date()
			let dateStr = DateFormatter.cached.string(from: ts)

			let categoryText = fixedCategory?.rawValue.uppercased()
			let ball = color(for: severity)

			var prefix =
				"[\(dateStr)] \(ball)"

			if let categoryText = categoryText {
				prefix += " [\(categoryText)]"
			}

			let ending = color(for: severity)

			if let error {
				print("\(prefix) \(message()) | error=\(error) \(ending)")
			} else {
				print("\(prefix) \(message()) \(ending)")
			}
		#endif
	}
}

extension DateFormatter {
	fileprivate static let cached: DateFormatter = {
		let df = DateFormatter()
		df.dateFormat = "HH:mm:ss.SSS"
		return df
	}()
}
