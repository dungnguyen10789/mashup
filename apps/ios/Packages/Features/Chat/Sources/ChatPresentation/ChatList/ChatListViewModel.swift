import SwiftUI
import ChatDomain

@MainActor
public class ChatListViewModel: ObservableObject {
	@Published var email: String = ""
	@Published var isLoading: Bool = false
	@Published var errorMessage: String?
	
	private let useCase: GetChatListUseCase
	
	public init(useCase: GetChatListUseCase) {
		self.useCase = useCase
	}
}
