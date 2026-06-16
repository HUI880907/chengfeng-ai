import SwiftUI

struct AppTheme {
    static let primary = Color(red: 0.07, green: 0.49, blue: 0.98)
    static let secondary = Color(red: 0.38, green: 0.45, blue: 0.56)
    static let success = Color(red: 0.38, green: 0.8, blue: 0.5)
    static let warning = Color(red: 0.96, green: 0.77, blue: 0.2)
    static let error = Color(red: 0.96, green: 0.26, blue: 0.26)
    static let info = Color(red: 0.2, green: 0.56, blue: 0.9)
    static let background = Color(UIColor.systemBackground)
    static let secondaryBackground = Color(UIColor.secondarySystemBackground)
    static let tertiaryBackground = Color(UIColor.tertiarySystemBackground)
    static let foreground = Color(UIColor.label)
    static let secondaryForeground = Color(UIColor.secondaryLabel)
    static let border = Color(UIColor.separator)
    static let bubbleUser = AppTheme.primary
    static let bubbleAssistant = Color(UIColor.secondarySystemBackground)
}

enum AppThemeType: String, CaseIterable {
    case system
    case light
    case dark
    
    var displayName: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色模式"
        case .dark: return "深色模式"
        }
    }
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
