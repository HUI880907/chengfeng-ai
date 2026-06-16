import Foundation

class TokenCounter {
    static let shared = TokenCounter()
    
    private init() {}
    
    func count(text: String) -> Int {
        let chars = text.count
        let estimatedTokens = Int(Double(chars) * 0.7)
        return max(estimatedTokens, 1)
    }
    
    func count(messages: [Message]) -> Int {
        return messages.reduce(0) { $0 + count(text: $1.content) }
    }
    
    func estimateCost(tokens: Int) -> Double {
        let pricePerToken = 0.000002
        return Double(tokens) * pricePerToken
    }
    
    func formatCost(_ cost: Double) -> String {
        if cost < 0.01 {
            return String(format: "¥%.4f", cost)
        } else {
            return String(format: "¥%.2f", cost)
        }
    }
}
