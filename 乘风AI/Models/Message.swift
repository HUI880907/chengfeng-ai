import Foundation

enum MessageRole: String, Codable, CaseIterable {
    case user = "user"
    case assistant = "assistant"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .user: return "用户"
        case .assistant: return "助手"
        case .system: return "系统"
        }
    }
}

struct Message: Identifiable, Codable, Equatable {
    let id: String
    var content: String
    let role: MessageRole
    let timestamp: Date
    var attachments: [Attachment]?
    
    init(id: String = UUID().uuidString, content: String, role: MessageRole, timestamp: Date = Date(), attachments: [Attachment]? = nil) {
        self.id = id
        self.content = content
        self.role = role
        self.timestamp = timestamp
        self.attachments = attachments
    }
}
