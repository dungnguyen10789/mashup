import SwiftUI
import ChatDomain

public struct ChatDetailView: View {
	private let id: String
	private let type: ChatType
	
	public init(id: String, type: ChatType) {
		self.id = id
		self.type = type
	}

	public var body: some View {
		VStack(spacing: 20) {
			Text("Chat type: \(type)")
				.font(.largeTitle)
			
			Text("Chat id: \(id)")
				.font(.title)
			
		}
		.navigationTitle("Chat detail")
	}
}
