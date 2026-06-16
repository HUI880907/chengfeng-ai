import SwiftUI

struct RootView: View {
    @EnvironmentObject var conversationStore: ConversationStore
    @EnvironmentObject var modelScheduler: ModelScheduler
    @EnvironmentObject var clipboardService: ClipboardService
    @EnvironmentObject var quickPromptService: QuickPromptService
    @EnvironmentObject var chatViewModel: ChatViewModel
    
    @State private var showSidebar: Bool = true
    @State private var showSettings: Bool = false
    @State private var showExport: Bool = false
    
    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                SidebarView(
                    isVisible: $showSidebar,
                    showSettings: $showSettings,
                    showExport: $showExport
                )
                .frame(width: showSidebar ? 320 : 0)
                .clipped()
                
                if showSidebar {
                    Divider()
                }
                
                mainContent
            }
            .navigationTitle(conversationStore.currentConversation?.title ?? "乘风AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSidebar.toggle() }) {
                        Image(systemName: "sidebar.left")
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    ProviderSwitchBanner()
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 8) {
                        Button(action: { showExport = true }) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gear")
                        }
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showExport) {
                ExportPanelView()
            }
            .onChange(of: clipboardService.clipboardContent) { newValue in
                if !newValue.isEmpty {
                    let prompts = quickPromptService.suggestPrompts(for: newValue)
                    if !prompts.isEmpty {
                        quickPromptService.suggestedPrompts = prompts
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var mainContent: some View {
        if let conversationId = conversationStore.selectedConversationId {
            MainChatView(conversationId: conversationId)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            welcomeView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var welcomeView: some View {
        VStack(spacing: 24) {
            Image(systemName: "brain.head.profile")
                .resizable()
                .frame(width: 128, height: 128)
                .foregroundColor(.accentColor)
            
            Text("欢迎使用乘风AI")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("智能对话助手，支持云端AI与本地模式")
                .font(.title2)
                .foregroundColor(.secondary)
            
            VStack(spacing: 12) {
                Button(action: createNewConversation) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("新建对话")
                    }
                    .padding(12)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                Button(action: { showSettings = true }) {
                    HStack(spacing: 8) {
                        Image(systemName: "gear")
                        Text("配置 API Key")
                    }
                    .padding(12)
                    .background(Color(UIColor.systemGray5))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
            }
            
            if !clipboardService.clipboardContent.isEmpty {
                VStack(spacing: 8) {
                    Text("剪贴板内容：")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(clipboardService.clipboardContent)
                        .font(.body)
                        .lineLimit(3)
                        .padding(8)
                        .background(Color(UIColor.systemGray5))
                        .cornerRadius(8)
                    
                    Button(action: {
                        chatViewModel.setInputText(clipboardService.clipboardContent)
                        createNewConversation()
                    }) {
                        Text("使用剪贴板内容")
                            .font(.footnote)
                            .padding(8)
                            .background(Color.accentColor.opacity(0.1))
                            .foregroundColor(.accentColor)
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("快速提示")
                    .font(.headline)
                
                ForEach(Array(quickPromptService.suggestedPrompts.prefix(4)), id: \.self) { prompt in
                    Button(action: {
                        chatViewModel.setInputText(prompt)
                        createNewConversation()
                    }) {
                        HStack {
                            Image(systemName: "lightbulb")
                                .foregroundColor(.accentColor)
                            
                            Text(prompt)
                                .lineLimit(1)
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                        .padding(8)
                        .background(Color(UIColor.systemBackground))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                        )
                    }
                }
            }
            .padding()
            
            Spacer()
            
            Text("当前模式：\(modelScheduler.currentProvider.displayName)")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding()
    }
    
    private func createNewConversation() {
        let conv = conversationStore.createConversation()
        conversationStore.selectConversation(conv.id)
    }
}
