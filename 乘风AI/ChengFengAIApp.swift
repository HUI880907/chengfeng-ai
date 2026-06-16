import SwiftUI

@main
struct ChengFengAIApp: App {
    @StateObject private var settingsStore: SettingsStore
    @StateObject private var conversationStore: ConversationStore
    @StateObject private var apiClient: QwenAPIClient
    @StateObject private var localModel: IOSLocalModelService
    @StateObject private var modelScheduler: ModelScheduler
    @StateObject private var speechService: SpeechService
    @StateObject private var clipboardService: ClipboardService = ClipboardService()
    @StateObject private var quickPromptService: QuickPromptService = QuickPromptService()
    @StateObject private var tokenUsageMonitor: TokenUsageMonitor
    @StateObject private var chatViewModel: ChatViewModel
    
    init() {
        let settings = SettingsStore.shared
        _settingsStore = StateObject(wrappedValue: settings)
        
        let apiClientInstance = QwenAPIClient(apiKey: settings.settings.apiKey)
        _apiClient = StateObject(wrappedValue: apiClientInstance)
        
        let localModelInstance = IOSLocalModelService()
        _localModel = StateObject(wrappedValue: localModelInstance)
        
        let scheduler = ModelScheduler(
            currentProvider: .qwenCloud,
            apiClient: apiClientInstance,
            localModel: localModelInstance
        )
        _modelScheduler = StateObject(wrappedValue: scheduler)
        
        let conversationStoreInstance = ConversationStore.shared
        _conversationStore = StateObject(wrappedValue: conversationStoreInstance)
        
        let speechServiceInstance = SpeechService()
        _speechService = StateObject(wrappedValue: speechServiceInstance)
        
        let tokenUsageMonitorInstance = TokenUsageMonitor()
        _tokenUsageMonitor = StateObject(wrappedValue: tokenUsageMonitorInstance)
        
        let chatVM = ChatViewModel(
            conversationStore: conversationStoreInstance,
            modelScheduler: scheduler,
            speechService: speechServiceInstance,
            tokenMonitor: tokenUsageMonitorInstance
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
