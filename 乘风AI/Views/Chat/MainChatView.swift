import SwiftUI

struct MainChatView: View {
    let conversationId: String
    
    @EnvironmentObject var conversationStore: ConversationStore
    @EnvironmentObject var modelScheduler: ModelScheduler
    @EnvironmentObject var chatViewModel: ChatViewModel
    
    @State private var scrollToBottom: Bool = false
    @State private var showSettings: Bool = false
    
    var body: some View {
        VStack(spacing: 0) {
            if let conversation = conversationStore.getConversation(conversationId) {
                MessageListView(messages: conversation.messages, scrollToBottom: $scrollToBottom)
            } else {
                emptyStateView
            }
            
            if modelScheduler.lastError != nil {
                errorBanner
            }
            
            ChatInputBarView(
                text: $chatViewModel.inputText,
                isSending: $chatViewModel.isSending,
                onSend: {
                    await chatViewModel.sendMessage(conversationId: conversationId)
                    scrollToBottom = true
                },
                onAttachment: { },
                onImage: { }
            )
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onChange(of: chatViewModel.isSending) { newValue in
            if !newValue {
                scrollToBottom = true
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "message.circle")
                .resizable()
                .frame(width: 64, height: 64)
                .foregroundColor(.secondary)
            
            Text("暂无对话")
                .font(.title)
                .foregroundColor(.secondary)
            
            Text("请选择或创建一个对话开始聊天")
                .font(.subheadline)
                .foregroundColor(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private var errorBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundColor(.orange)
            
            Text(modelScheduler.lastError ?? "")
                .font(.footnote)
                .foregroundColor(.orange)
            
            Spacer()
            
            Button(action: { modelScheduler.lastError = nil }) {
                Image(systemName: "xmark")
                    .foregroundColor(.secondary)
            }
        }
        .padding(8)
        .background(Color.orange.opacity(0.1))
        .transition(.slide)
    }
}
