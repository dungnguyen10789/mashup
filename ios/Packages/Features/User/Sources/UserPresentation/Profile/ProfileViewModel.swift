import AuthDomain
import CoreDomain
import SwiftUI
import UserDomain

@MainActor
public class ProfileViewModel: ObservableObject {
	@Published var isLoading: Bool = false
	@Published var errorMessage: String?
	@Published var user: UserEntity?

	private let localizationService: LocalizationServiceProtocol
	private let loadStoredProfileUseCase: LoadStoredProfileUseCase
	private let logoutUseCase: LogoutUseCase
	private let getMyProfileUseCase: GetMyProfileUseCase
	
	public init(
		localizationService: LocalizationServiceProtocol,
		loadStoredProfileUseCase: LoadStoredProfileUseCase,
		logoutUseCase: LogoutUseCase,
		getMyProfileUseCase: GetMyProfileUseCase
		
	) {
		self.localizationService = localizationService
		self.loadStoredProfileUseCase = loadStoredProfileUseCase
		self.logoutUseCase = logoutUseCase
		self.getMyProfileUseCase = getMyProfileUseCase
	}

	func loadProfile() {
		Task {
			let profile =  try await loadStoredProfileUseCase.execute()
			self.user = profile
		}
	}

	func logout() {
		isLoading = true
		Task {
			defer { isLoading = false }
			do {
				let _ = try await logoutUseCase.execute()
			} catch {
				errorMessage = error.localizedDescription
			}
		}
	}
	
	func updateLanguage() {
		let currentLanguage = localizationService.currentLanguage
		localizationService.setLanguage(currentLanguage == .english ? .vietnamese : .english)
	}
}
