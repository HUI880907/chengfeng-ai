import SwiftUI

struct SidebarView: View {
    @Binding var isVisible: Bool
    @Binding var showSettings: Bool
    @Binding var showExport: Bool
    
    @EnvironmentObject var conversationStore: ConversationStore
    @EnvironmentObject var modelScheduler: ModelScheduler
    @EnvironmentObject var tokenUsageMonitor: TokenUsageMonitor
    
    var body: some View {
        List {
            Section(header: Text("对话")) {
                Button(action: createNewConversation) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.accentColor)
                        
                        Text("新建对话")
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    .padding(4)
                }
                
                ForEach(conversationStore.conversations) { conversation in
                    Button(action: { selectConversation(conversation.id) }) {
                        HStack(spacing: 8) {
                            Image(systemName: "message.circle")
                                .foregroundColor(conversationStore.selectedConversationId == conversation.id ? .accentColor : .secondary)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(conversation.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                
                                if let lastMessage = conversation.messages.last {
                                    Text(lastMessage.content.prefix(30) + (lastMessage.content.count > 30 ? "..." : ""))
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                } else {
                                    Text("暂无消息")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            
                            Spacer()
                            
                            Text(String(conversation.messageCount))
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(4)
                                .background(Color(UIColor.systemGray6))
                                .cornerRadius(4)
                        }
                        .padding(4)
                    }
                    .listRowBackground(conversationStore.selectedConversationId == conversation.id ? Color.accentColor.opacity(0.1) : Color.clear)
                    .contextMenu {
                        Button(role: .destructive) {
                            deleteConversation(conversation.id)
                        } label: {
                            Label("删除对话", systemImage: "trash")
                        }
                    }
                }
            }
            
            Section(header: Text("当前模式")) {
                HStack(spacing: 8) {
                    Image(systemName: modelScheduler.currentProvider.isLocal ? "harddrive" : "cloud")
                        .foregroundColor(modelScheduler.currentProvider.isLocal ? .orange : .blue)
                    
                    Text(modelScheduler.currentProvider.displayName)
                        .font(.headline)
                    
                    Spacer()
                    
                    Button(action: toggleProvider) {
                        Text(modelScheduler.currentProvider.isLocal ? "切换云端" : "切换本地")
                            .font(.caption)
                            .padding(6)
                            .background(Color.accentColor.opacity(0.1))
                            .foregroundColor(.accentColor)
                            .cornerRadius(8)
                    }
                }
                .padding(4)
            }
            
            Section(header: Text("Token使用")) {
                HStack {
                    Image(systemName: "number.circle")
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("本月：\(tokenUsageMonitor.formattedTokenCount(tokenUsageMonitor.monthlyTokens))")
                            .font(.subheadline)
                        Text("今日：\(tokenUsageMonitor.formattedTokenCount(tokenUsageMonitor.todayTokens))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(tokenUsageMonitor.formatCost(tokenUsageMonitor.estimateCost(tokens: tokenUsageMonitor.monthlyTokens)))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(4)
            }
            
            Section(header: Text("管理")) {
                Button(action: { showSettings = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "gear")
                            .foregroundColor(.secondary)
                        
                        Text("设置")
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(4)
                }
                
                Button(action: { showExport = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.secondary)
                        
                        Text("导出对话")
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(4)
                }
            }
            
            Section(header: Text("关于")) {
                HStack(spacing: 8) {
                    Image(systemName: "info.circle")
                        .foregroundColor(.secondary)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("乘风AI")
                            .font(.headline)
                        
                        Text("版本 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(4)
            }
        }
        .listStyle(.insetGrouped)
        .frame(minWidth: 280)
    }
    
    private func createNewConversation() {
        let conv = conversationStore.createConversation()
        conversationStore.selectConversation(conv.id)
    }
    
    private func selectConversation(_ id: String) {
        conversationStore.selectConversation(id)
    }
    
    private func deleteConversation(_ id: String) {
        conversationStore.deleteConversation(id)
    }
    
    private func toggleProvider() {
        if modelScheduler.currentProvider == .qwenCloud {
            modelScheduler.currentProvider = .iosLocal
        } else {
            modelScheduler.currentProvider = .qwenCloud
        }
    }
}
