import Foundation
import Combine

class QwenAPIClient: ObservableObject {
    var baseURL: String
    var apiKey: String
    var model: String
    var urlSession: URLSession
    
    init(apiKey: String, baseURL: String = "https://dashscope.aliyuncs.com/compatible-mode/v1", model: String = "qwen3.5-9b-chat", urlSession: URLSession = .shared) {
        self.apiKey = apiKey
        self.baseURL = baseURL
        self.model = model
        self.urlSession = urlSession
    }
    
    func sendMessage(messages: [Message], completion: @escaping (Result<String, Error>) -> Void) {
        Task { [weak self] in
            guard let self = self else { return }
            do {
                let result = try await self.sendMessageAsync(messages: messages)
                completion(.success(result))
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func sendMessageAsync(messages: [Message]) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw QwenAPIError.apiKeyMissing
        }
        
        let request = try buildRequest(messages: messages)
        let (data, response) = try await urlSession.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw QwenAPIError.networkError
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            return try parseResponse(data: data)
        case 401:
            throw QwenAPIError.invalidAPIKey
        case 429:
            throw QwenAPIError.rateLimit
        case 400...499:
            if let errorInfo = try? JSONDecoder().decode(ErrorWrapper.self, from: data) {
                if errorInfo.error?.message?.lowercased().contains("token") ?? false {
                    throw QwenAPIError.tokenExceeded
                }
            }
            throw QwenAPIError.invalidResponse
        case 500...599:
            throw QwenAPIError.networkError
        default:
            throw QwenAPIError.invalidResponse
        }
    }
    
    private func buildRequest(messages: [Message], stream: Bool = false) throws -> URLRequest {
        guard let url = URL(string: baseURL + "/chat/completions") else {
            throw QwenAPIError.networkError
        }
        
        let apiMessages = messages.map { ChatMessage(role: $0.role.rawValue, content: $0.content) }
        let body = RequestBody(model: model, messages: apiMessages, stream: stream)
        let jsonData = try JSONEncoder().encode(body)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        request.timeoutInterval = 30
        
        return request
    }
    
    private func parseResponse(data: Data) throws -> String {
        let wrapper = try JSONDecoder().decode(ResponseWrapper.self, from: data)
        guard let text = wrapper.choices?.first?.message?.content else {
            throw QwenAPIError.invalidResponse
        }
        return text
    }
    
    private struct RequestBody: Encodable {
        let model: String
        let messages: [ChatMessage]
        let stream: Bool?
    }
    
    private struct ChatMessage: Encodable {
        let role: String
        let content: String
    }
    
    private struct ResponseWrapper: Decodable {
        let choices: [Choice]?
    }
    
    private struct Choice: Decodable {
        let message: ChatResponseMessage?
    }
    
    private struct ChatResponseMessage: Decodable {
        let content: String?
    }
    
    private struct ErrorWrapper: Decodable {
        let error: ErrorInfo?
    }
    
    private struct ErrorInfo: Decodable {
        let message: String?
    }
}

enum QwenAPIError: Error, LocalizedError {
    case networkError
    case rateLimit
    case tokenExceeded
    case invalidResponse
    case apiKeyMissing
    case invalidAPIKey
    
    var errorDescription: String? {
        switch self {
        case .networkError: return "网络连接异常，请检查网络后重试。"
        case .rateLimit: return "请求过于频繁，请稍后再试。"
        case .tokenExceeded: return "消息内容过长，超出模型 token 限制。"
        case .invalidResponse: return "服务器响应异常，请稍后重试。"
        case .apiKeyMissing: return "未配置 API Key，请在设置中填写。"
        case .invalidAPIKey: return "API Key 无效，请检查后重试。"
        }
    }
}
