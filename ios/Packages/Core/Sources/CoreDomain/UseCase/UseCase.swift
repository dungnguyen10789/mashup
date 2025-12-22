/// Base abstraction for an application use case (interactor).
///
/// Each use case defines its own `Input` and `Output` types and
/// exposes a single async `execute` entry point.
public protocol UseCase {
	associatedtype Input
	associatedtype Output

	func execute(_ input: Input) async throws -> Output
}

/// Marker input type for use cases that do not require any parameters.
public struct EmptyInput {
	public init() {}
}

extension UseCase where Input == EmptyInput {
	/// Convenience overload for use cases that accept `EmptyInput`.
	public func execute() async throws -> Output {
		try await execute(.init())
	}
}
