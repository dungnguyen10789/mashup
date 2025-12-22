import AuthDI
import AuthData
import AuthDomain
import ChatDI
import ChatData
import ChatDomain
import CoreDomain
import CoreInfra
import UserDI
import UserData
import UserDomain

/// Composition root for Core and feature modules.
///
/// This type is responsible for wiring infra (network, interceptor, repositories)
/// into higher-level feature DI modules (AuthDI, ChatDI, UserDI).
class CoreDI {
	private let coreServices: CoreServicesModule
	let userSessionService: UserSessionServiceProtocol = UserSessionService()

	init(coreServices: CoreServicesModule) {
		self.coreServices = coreServices
	}

	/// Builder for app-wide default HTTP headers.
	private lazy var baseHeadersInterceptor = BaseHeadersInterceptor(
		getContext: { [
			localizationService = coreServices.localizationService,
			sessionService = userSessionService
		] in
			RequestContext(
				locale: localizationService.currentLanguage,
				userId: sessionService.currentUserId
			)
		}
	)

	/// Public network client used for unauthenticated calls such as token refresh.
	/// Constructed first because it does not depend on auth-related state.
	private(set) lazy var publicNetworkService = PublicNetworkService(
		config: coreServices.config,
		baseHeadersInterceptor: baseHeadersInterceptor,
		logger: coreServices.logger.scoped(category: .network)
	)

	private(set) lazy var tokenRepository = TokenRepositoryImpl(
		network: publicNetworkService,
		storage: coreServices.tokenStorage
	)

	// 2. Interceptor uses publicNetworkService via lazy
	private(set) lazy var authInterceptor = AuthInterceptor(
		storage: coreServices.tokenStorage,
		refreshProvider: { [weak self] in
			guard let self = self else { return }
			let _ = try await tokenRepository.refreshToken()
		}
	)

	// 3. Main NetworkService
	private(set) lazy var networkService = NetworkService(
		config: coreServices.config,
		interceptor: authInterceptor,
		baseHeadersInterceptor: baseHeadersInterceptor,
		logger: coreServices.logger.scoped(category: .network)
	)

	private lazy var authRepository = AuthRepositoryImpl(
		network: networkService,
		storage: coreServices.tokenStorage
	)
	private lazy var chatRepository = ChatRepositoryImpl(
		network: networkService
	)

	private lazy var userLocalDataSource: UserLocalDataSource = UserLocalDataSourceImpl()
	
	private lazy var userRepository = UserRepositoryImpl(
		network: networkService,
		localDataSource: userLocalDataSource,
		sessionService: userSessionService
	)

	@MainActor
	func makeChatModule() -> ChatDI {
		return ChatDI(
			repository: chatRepository,
			notificationService: coreServices.notificationService,
			logger: coreServices.logger.scoped(category: .chat)
		)
	}

	@MainActor
	func makeAuthModule() -> AuthDI {
		return AuthDI(
			repository: authRepository,
			notificationService: coreServices.notificationService,
			logger: coreServices.logger.scoped(category: .auth)
		)
	}

	@MainActor
	func makeUserModule() -> UserDI {
		return UserDI(
			repository: userRepository,
			authRepository: authRepository,
			localizationService: coreServices.localizationService,
			logger: coreServices.logger.scoped(category: .user)
		)
	}
}
