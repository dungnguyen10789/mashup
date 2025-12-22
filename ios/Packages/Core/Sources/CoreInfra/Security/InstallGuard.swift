import Foundation

public struct InstallGuard {
	private static let installKey = "has_run_before"
	
	public static func clearKeychainIfNeeded(
		_ clearAction: @escaping () async -> Void
	) async {
		let hasRunBefore = UserDefaults.standard.bool(forKey: installKey)
		guard !hasRunBefore else { return }
		
		await clearAction()
		UserDefaults.standard.set(true, forKey: installKey)
	}
}
