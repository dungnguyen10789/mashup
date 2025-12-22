import Foundation

/// Decorator that adds structured logging around any `UseCase`.
///
/// This allows cross-cutting concerns (observability, metrics, etc.)
/// to be composed without changing the underlying use case implementation.
public struct WithLoggingUseCase<Base: UseCase>: UseCase {
	public typealias Input = Base.Input
	public typealias Output = Base.Output

	private let base: Base
	private let logger: LoggerProtocol
	private let name: String

	public init(base: Base, logger: LoggerProtocol, name: String) {
		self.base = base
		self.logger = logger
		self.name = name
	}

	public func execute(_ input: Input) async throws -> Output {
		logger.debug("[UseCase] \(name) started")
		do {
			let result = try await base.execute(input)
			logger.debug("[UseCase] \(name) succeeded")
			return result
		} catch {
			logger.error(
				"[UseCase] \(name) failed",
				error: String(describing: error)
			)
			throw error
		}
	}
}
