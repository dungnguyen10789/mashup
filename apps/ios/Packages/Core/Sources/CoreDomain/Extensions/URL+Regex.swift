import Foundation

extension URL {
	/// Returns the first captured group for the given regular expression pattern,
	/// or `nil` if no match is found.
	/// Example: pattern "chats/([0-9]+)", url ".../chats/123" -> returns "123".
	public func extractValue(for pattern: String) -> String? {
		let string = self.absoluteString
		guard
			let regex = try? NSRegularExpression(
				pattern: pattern,
				options: .caseInsensitive
			)
		else { return nil }

		let nsString = string as NSString
		let results = regex.matches(
			in: string,
			options: [],
			range: NSRange(location: 0, length: nsString.length)
		)

		// Return the first capture group (index 1) if available
		if let match = results.first, match.numberOfRanges > 1 {
			return nsString.substring(with: match.range(at: 1))
		}
		return nil
	}
}
