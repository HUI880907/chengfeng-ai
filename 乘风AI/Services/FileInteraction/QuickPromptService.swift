import Foundation
import Combine

class QuickPromptService: ObservableObject {
    @Published var suggestedPrompts: [String] = []
    
    private let defaultPrompts = [
        "帮我写一封邮件",
        "写一篇工作总结",
        "解释一下量子计算",
        "翻译这段话",
        "生成一个待办清单",
        "写一首诗",
        "帮我修改文案",
        "推荐一本书"
    ]
    
    init() {
        suggestedPrompts = Array(defaultPrompts.shuffled().prefix(4))
    }
    
    func suggestPrompts(for clipboardContent: String) -> [String] {
        if clipboardContent.isEmpty {
            return Array(defaultPrompts.shuffled().prefix(4))
        }
        
        var suggestions: [String] = []
        
        if clipboardContent.contains("@") && clipboardContent.contains(".") {
            suggestions.append("帮我写一封邮件给这个地址")
        }
        if clipboardContent.count > 50 {
            suggestions.append("总结这段文字")
            suggestions.append("简化这段内容")
        }
        if clipboardContent.rangeOfCharacter(from: .decimalDigits) != nil {
            suggestions.append("分析这些数据")
        }
        
        suggestions += defaultPrompts.shuffled().prefix(max(0, 4 - suggestions.count))
        
        return suggestions
    }
    
    func refreshPrompts() {
        suggestedPrompts = Array(defaultPrompts.shuffled().prefix(4))
    }
}
