import AuthDomain
import CoreDomain
import SwiftUI
import UserDomain

@MainActor
public protocol UserFactoryProtocol {
	func makeProfileView() -> ProfileView
}

public struct UserFactory: UserFactoryProtocol {
	private let router: UserRouter
	private let localizationService: LocalizationServiceProtocol
	private let loadStoredProfileUseCase: LoadStoredProfileUseCase
	private let getMyProfileUseCase: GetMyProfileUseCase
	private let getUserProfileUseCase: GetUserProfileUseCase
	private let logoutUseCase: LogoutUseCase

	public init(
		router: UserRouter,
		localizationService: LocalizationServiceProtocol,
		loadStoredProfileUseCase: LoadStoredProfileUseCase,
		getMyProfileUseCase: GetMyProfileUseCase,
		getUserProfileUseCase: GetUserProfileUseCase,
		logoutUseCase: LogoutUseCase
	) {
		self.router = router
		self.localizationService = localizationService
		self.loadStoredProfileUseCase = loadStoredProfileUseCase
		self.getMyProfileUseCase = getMyProfileUseCase
		self.getUserProfileUseCase = getUserProfileUseCase
		self.logoutUseCase = logoutUseCase
	}

	public func makeProfileView() -> ProfileView {
		let vm = ProfileViewModel(
			localizationService: localizationService,
			loadStoredProfileUseCase: loadStoredProfileUseCase,
			logoutUseCase: logoutUseCase,
			getMyProfileUseCase: getMyProfileUseCase
			
		)
		return ProfileView(vm: vm)
	}
}
