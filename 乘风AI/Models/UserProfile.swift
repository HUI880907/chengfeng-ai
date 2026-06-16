import Foundation

struct UserProfile: Codable, Equatable {
    let id: String
    var name: String
    var avatar: String?
    var createdAt: Date
    
    init(id: String = UUID().uuidString, name: String = "用户", avatar: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.avatar = avatar
        self.createdAt = createdAt
    }
}
