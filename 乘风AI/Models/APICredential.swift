import Foundation

struct APICredential: Codable, Equatable {
    let apiKey: String
    let modelName: String
    let baseURL: String
    
    init(apiKey: String, modelName: String = AppConstants.defaultModel, baseURL: String = AppConstants.defaultBaseURL) {
        self.apiKey = apiKey
        self.modelName = modelName
        self.baseURL = baseURL
    }
    
    var isValid: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
