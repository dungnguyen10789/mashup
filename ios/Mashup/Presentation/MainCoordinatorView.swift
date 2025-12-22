import AuthPresentation
import ChatDI
import CoreInfra
import SwiftUI
import UserDI

public enum MainTabRoute: Hashable {
	case chat
	case profile
}

/// Top-level coordinator for the "main" authenticated area of the app.
///
/// Renders a tab bar with feature coordinators (Chat, User) created via DI modules.
struct MainCoordinatorView: View {
	let container: AppDIContainer

	@State private var selectedTab: Int = 0
	
	/// Feature DI module for the Chat feature.
	private let chatModule: ChatDI
	/// Feature DI module for the User/Profile feature.
	private let userModule: UserDI

	init(container: AppDIContainer) {
		self.container = container
		// Cache DI modules per MainCoordinatorView instance to avoid recreating routers/use cases.
		self.chatModule = container.coreDI.makeChatModule()
		self.userModule = container.coreDI.makeUserModule()
	}

	var body: some View {
		TabView(selection: $selectedTab) {
			chatModule.makeChatCoordinatorView()
				.tabItem {
					Label("chat", systemImage: "message")
				}
				.tag(MainTabRoute.chat)

			userModule.makeUserCoordinatorView()
				.tabItem {
					Label("profile", systemImage: "person")
				}
				.tag(MainTabRoute.profile)
		}
		.onAppear {
			Task {
				userModule.fetchAndSyncProfile()
			}
		}
	}
}
