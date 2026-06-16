import Foundation

struct Conversation: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var messages: [Message]
    let createdAt: Date
    var updatedAt: Date
    
    init(id: String = UUID().uuidString, title: String = "新对话", messages: [Message] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.messages = messages
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    mutating func addMessage(_ message: Message) {
        messages.append(message)
        updatedAt = Date()
        if title == "新对话" && message.role == .user {
            title = String(message.content.prefix(20)) + (message.content.count > 20 ? "..." : "")
        }
    }
    
    var messageCount: Int {
        messages.count
    }
    
    var lastMessage: Message? {
        messages.last
    }
}
