import Foundation

struct APICredential: Codable, Equatable {
    let apiKey: String
    let modelName: String
    let baseURL: String
    
    init(apiKey: String, modelName: String = "qwen3.5-9b-chat", baseURL: String = "https://dashscope.aliyuncs.com/compatible-mode/v1") {
        self.apiKey = apiKey
        self.modelName = modelName
        self.baseURL = baseURL
    }
    
    var isValid: Bool {
        !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
