import Foundation
import Combine

class SettingsStore: ObservableObject {
    static let shared = SettingsStore()
    
    @Published var settings: AppSettings {
        didSet {
            saveSettings()
        }
    }
    
    private let settingsKey = "ChengFengAI_Settings"
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let savedSettings = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = savedSettings
        } else {
            settings = AppSettings.default
        }
    }
    
    private func saveSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: settingsKey)
        }
    }
    
    func reset() {
        settings = AppSettings.default
    }
}
