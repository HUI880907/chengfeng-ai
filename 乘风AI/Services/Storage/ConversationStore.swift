import Foundation
import Combine

class ConversationStore: ObservableObject {
    static let shared = ConversationStore()
    
    @Published var conversations: [Conversation] = [] {
        didSet {
            saveConversations()
        }
    }
    
    @Published var selectedConversationId: String?
    
    private let fileManager = FileManager.default
    private var conversationsURL: URL {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("chenfeng_conversations.json")
    }
    
    private init() {
        loadConversations()
        if conversations.isEmpty {
            let _ = createConversation()
        }
    }
    
    private func loadConversations() {
        guard fileManager.fileExists(atPath: conversationsURL.path) else {
            conversations = []
            return
        }
        
        do {
            let data = try Data(contentsOf: conversationsURL)
            conversations = try JSONDecoder().decode([Conversation].self, from: data)
        } catch {
            conversations = []
        }
    }
    
    private func saveConversations() {
        do {
            let data = try JSONEncoder().encode(conversations)
            try data.write(to: conversationsURL)
        } catch {
            print("[ConversationStore] Save failed: \(error.localizedDescription)")
        }
    }
    
    func createConversation() -> Conversation {
        let conversation = Conversation()
        conversations.insert(conversation, at: 0)
        selectedConversationId = conversation.id
        return conversation
    }
    
    func deleteConversation(_ conversationId: String) {
        conversations.removeAll { $0.id == conversationId }
        if selectedConversationId == conversationId {
            selectedConversationId = conversations.first?.id
        }
    }
    
    func addMessage(to conversationId: String, message: Message) {
        if let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations[index].addMessage(message)
        }
    }
    
    func getConversation(_ id: String) -> Conversation? {
        return conversations.first { $0.id == id }
    }
    
    func updateConversationTitle(_ id: String, title: String) {
        if let index = conversations.firstIndex(where: { $0.id == id }) {
            conversations[index].title = title
        }
    }
    
    func selectConversation(_ id: String) {
        selectedConversationId = id
    }
    
    var currentConversation: Conversation? {
        if let id = selectedConversationId {
            return getConversation(id)
        }
        return nil
    }
}
