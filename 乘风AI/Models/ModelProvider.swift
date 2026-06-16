import Foundation

enum ModelProviderType: String, Codable, CaseIterable {
    case qwenCloud = "cloud"
    case iosLocal = "local"
    
    var displayName: String {
        switch self {
        case .qwenCloud: return "云端AI"
        case .iosLocal: return "本地助手"
        }
    }
    
    var isLocal: Bool {
        self == .iosLocal
    }
    
    var iconName: String {
        switch self {
        case .qwenCloud: return "cloud"
        case .iosLocal: return "harddrive"
        }
    }
}

struct ModelProvider: Codable {
    let type: ModelProviderType
    let name: String
    let apiKey: String?
    let modelName: String?
}
