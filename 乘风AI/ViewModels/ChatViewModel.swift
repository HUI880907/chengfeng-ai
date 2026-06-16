import Foundation
import SwiftUI
import Combine

class ChatViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var isSending: Bool = false
    @Published var errorMessage: String? = nil
    
    private let conversationStore: ConversationStore
    private let modelScheduler: ModelScheduler
    private let speechService: SpeechService
    private let tokenMonitor: TokenUsageMonitor
    
    private var cancellables = Set<AnyCancellable>()
    
    init(conversationStore: ConversationStore, modelScheduler: ModelScheduler, speechService: SpeechService, tokenMonitor: TokenUsageMonitor) {
        self.conversationStore = conversationStore
        self.modelScheduler = modelScheduler
        self.speechService = speechService
        self.tokenMonitor = tokenMonitor
    }
    
    func sendMessage(conversationId: String) async {
        let textToSend = inputText
        guard !textToSend.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let userMessage = Message(content: textToSend, role: .user)
        conversationStore.addMessage(to: conversationId, message: userMessage)
        
        DispatchQueue.main.async {
            self.inputText = ""
            self.isSending = true
            self.errorMessage = nil
        }
        
        guard let conversation = conversationStore.getConversation(conversationId) else {
            DispatchQueue.main.async {
                self.isSending = false
                self.errorMessage = "找不到对话"
            }
            return
        }
        
        await modelScheduler.sendToModel(messages: conversation.messages) { [weak self] result in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isSending = false
                
                switch result {
                case .success(let text):
                    let assistantMessage = Message(content: text, role: .assistant)
                    self.conversationStore.addMessage(to: conversationId, message: assistantMessage)
                    
                    let tokenCount = TokenCounter.shared.count(text: textToSend) + TokenCounter.shared.count(text: text)
                    self.tokenMonitor.addTokens(tokenCount)
                    
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func speak(message: Message) {
        if speechService.isSpeaking {
            speechService.stop()
        } else {
            speechService.speak(text: message.content)
        }
    }
    
    func copyMessage(_ message: Message) {
        UIPasteboard.general.string = message.content
    }
    
    func clearInput() {
        inputText = ""
    }
    
    func cancelSending() {
        modelScheduler.cancelCurrentRequest()
        isSending = false
    }
    
    func setInputText(_ text: String) {
        inputText = text
    }
}
