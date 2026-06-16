import Foundation

enum AIModeStrategy: String, Codable, CaseIterable {
    case auto = "自动"
    case forceCloud = "仅云端"
    case forceLocal = "仅本地"
    
    var displayName: String {
        switch self {
        case .auto: return "自动切换"
        case .forceCloud: return "强制云端AI"
        case .forceLocal: return "强制本地助手"
        }
    }
    
    var description: String {
        switch self {
        case .auto: return "根据网络状态和API Key自动选择"
        case .forceCloud: return "始终使用云端AI（需要有效API Key）"
        case .forceLocal: return "始终使用本地助手（离线模式）"
        }
    }
}

struct AppSettings: Codable, Equatable {
    var apiKey: String = ""
    var defaultModel: String = "qwen3.5-9b-chat"
    var aiModeStrategy: AIModeStrategy = .auto
    var speechRate: Double = 0.5
    var speechPitch: Double = 1.0
    var speechLanguage: String = "zh-CN"
    var theme: String = "system"
    var enableSpeech: Bool = true
    var enableClipboard: Bool = true
    
    static let `default`: AppSettings = AppSettings()
}
