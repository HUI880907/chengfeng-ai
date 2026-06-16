import SwiftUI

@main
struct ChengFengAIApp: App {
    @StateObject private var settingsStore: SettingsStore
    @StateObject private var conversationStore: ConversationStore
    @StateObject private var apiClient: QwenAPIClient
    @StateObject private var localModel: IOSLocalModelService
    @StateObject private var modelScheduler: ModelScheduler
    @StateObject private var speechService: SpeechService
    @StateObject private var clipboardService: ClipboardService
    @StateObject private var quickPromptService: QuickPromptService
    @StateObject private var tokenUsageMonitor: TokenUsageMonitor
    @StateObject private var chatViewModel: ChatViewModel
    
    init() {
        let settings = SettingsStore()
        _settingsStore = StateObject(wrappedValue: settings)
        
        let conv = ConversationStore()
        _conversationStore = StateObject(wrappedValue: conv)
        
        let api = QwenAPIClient(apiKey: settings.settings.apiKey)
        _apiClient = StateObject(wrappedValue: api)
        
        let local = IOSLocalModelService()
        _localModel = StateObject(wrappedValue: local)
        
        let scheduler = ModelScheduler(
            currentProvider: .qwenCloud,
            apiClient: api,
            localModel: local
        )
        _modelScheduler = StateObject(wrappedValue: scheduler)
        
        let speech = SpeechService()
        _speechService = StateObject(wrappedValue: speech)
        _clipboardService = StateObject(wrappedValue: ClipboardService())
        _quickPromptService = StateObject(wrappedValue: QuickPromptService())
        
        let tokenMonitor = TokenUsageMonitor()
        _tokenUsageMonitor = StateObject(wrappedValue: tokenMonitor)
        
        let chatVM = ChatViewModel(
            conversationStore: conv,
            modelScheduler: scheduler,
            speechService: speech,
            tokenMonitor: tokenMonitor
        )
        _chatViewModel = StateObject(wrappedValue: chatVM)
        
        scheduler.configure(with: settings)
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(settingsStore)
                .environmentObject(conversationStore)
                .environmentObject(apiClient)
                .environmentObject(localModel)
                .environmentObject(modelScheduler)
                .environmentObject(speechService)
                .environmentObject(clipboardService)
                .environmentObject(quickPromptService)
                .environmentObject(tokenUsageMonitor)
                .environmentObject(chatViewModel)
                .environment(\.locale, .init(identifier: "zh_CN"))
        }
    }
}
