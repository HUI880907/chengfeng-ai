import SwiftUI

struct MessageListView: View {
    let messages: [Message]
    @Binding var scrollToBottom: Bool
    @State private var proxy: ScrollViewProxy? = nil
    
    var body: some View {
        ScrollViewReader { scrollProxy in
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(messages) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                    }
                }
                .padding(.vertical, 8)
            }
            .onAppear {
                proxy = scrollProxy
                scrollToLast()
            }
            .onChange(of: messages.count) { _ in
                scrollToLast()
            }
            .onChange(of: scrollToBottom) { newValue in
                if newValue {
                    scrollToLast()
                    scrollToBottom = false
                }
            }
        }
        .background(Color(UIColor.systemBackground))
    }
    
    private func scrollToLast() {
        DispatchQueue.main.async {
            if let id = messages.last?.id {
                withAnimation(.easeOut) {
                    proxy?.scrollTo(id, anchor: .bottom)
                }
            }
        }
    }
}
