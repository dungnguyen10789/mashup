import AuthDomain
import CoreDomain
import SwiftUI
import UserData
import UserDomain
import UserPresentation

public struct UserDI {
	private let router: UserRouter
	private let repository: UserRepositoryProtocol
	private let authRepository: AuthRepositoryProtocol
	private let localizationService: LocalizationServiceProtocol
	private let logger: LoggerProtocol

	public init(
		repository: UserRepositoryProtocol,
		authRepository: AuthRepositoryProtocol,
		localizationService: LocalizationServiceProtocol,
		logger: LoggerProtocol
	) {
		self.repository = repository
		self.authRepository = authRepository
		self.localizationService = localizationService
		self.logger = logger
		self.router = UserRouter(logger: logger)
	}

	@MainActor
	public func fetchAndSyncProfile() {
		Task {
			let useCase = GetMyProfileUseCase(repository: repository)
			let _ = try await useCase.execute()
		}
	}
	
	@MainActor
	public func makeUserCoordinatorView()
		-> some View
	{
		let getMyProfileUseCase = GetMyProfileUseCase(repository: repository)
		let loadStoredProfileUseCase = LoadStoredProfileUseCase(repository: repository)
		let getUserProfileUseCase = GetUserProfileUseCase(
			repository: repository
		)
		let logoutUseCase = LogoutUseCase(repository: authRepository)

		let factory = UserFactory(
			router: router,
			localizationService: localizationService,
			loadStoredProfileUseCase: loadStoredProfileUseCase,
			getMyProfileUseCase: getMyProfileUseCase,
			getUserProfileUseCase: getUserProfileUseCase,
			logoutUseCase: logoutUseCase
		)

		return UserCoordinatorView(router: router, factory: factory)
	}
}
