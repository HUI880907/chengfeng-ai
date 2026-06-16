import Foundation
import Combine

class IOSLocalModelService: ObservableObject {
    func sendMessage(_ content: String, context: [Message]?) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else {
                    continuation.resume(throwing: LocalModelError.localModelUnavailable)
                    return
                }
                
                let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmed.isEmpty else {
                    continuation.resume(throwing: LocalModelError.contentTooComplex)
                    return
                }
                
                var attachmentsText = ""
                if let context = context {
                    for msg in context {
                        if let attachments = msg.attachments, !attachments.isEmpty {
                            attachmentsText += self.extractText(from: attachments)
                        }
                    }
                }
                
                if let reply = self.handleGreeting(content: trimmed) {
                    continuation.resume(returning: reply)
                    return
                }
                if let reply = self.handleDateQuery(content: trimmed) {
                    continuation.resume(returning: reply)
                    return
                }
                if let reply = self.handleWeatherQuery(content: trimmed) {
                    continuation.resume(returning: reply)
                    return
                }
                if let reply = self.handleTimeQuery(content: trimmed) {
                    continuation.resume(returning: reply)
                    return
                }
                if let reply = self.handleHelpQuery(content: trimmed) {
                    continuation.resume(returning: reply)
                    return
                }
                
                if !attachmentsText.isEmpty {
                    let summary = self.summarize(attachmentsText: attachmentsText, query: trimmed)
                    continuation.resume(returning: summary)
                    return
                }
                
                continuation.resume(returning: self.fallbackReply(for: trimmed))
            }
        }
    }
    
    private func handleGreeting(content: String) -> String? {
        let greetings = ["你好", "您好", "hi", "hello", "哈喽", "在吗", "在么", "嗨"]
        for g in greetings {
            if content.lowercased().contains(g.lowercased()) {
                return "你好！我是本地助手（离线模式）。我可以回答简单问题、读取本地文件内容。\n如需更智能的回答，请连接网络或配置云端 API。"
            }
        }
        return nil
    }
    
    private func handleDateQuery(content: String) -> String? {
        let keywords = ["今天", "日期", "几号", "星期", "今日"]
        guard keywords.contains(where: { content.contains($0) }) else { return nil }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 EEEE"
        let dateStr = formatter.string(from: Date())
        return "今天是 \(dateStr)。（本地回答）"
    }
    
    private func handleTimeQuery(content: String) -> String? {
        let keywords = ["现在几点", "几点钟", "时间", "几点了"]
        guard keywords.contains(where: { content.contains($0) }) else { return nil }
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm:ss"
        let timeStr = formatter.string(from: Date())
        return "当前时间为 \(timeStr)。（本地回答）"
    }
    
    private func handleWeatherQuery(content: String) -> String? {
        let keywords = ["天气", "下雨", "温度", "多冷", "多热", "气温"]
        guard keywords.contains(where: { content.contains($0) }) else { return nil }
        return "抱歉，本地助手无法实时查询天气。请连接网络后使用云端模型查询。"
    }
    
    private func handleHelpQuery(content: String) -> String? {
        let keywords = ["帮助", "怎么用", "help", "使用说明", "功能"]
        guard keywords.contains(where: { content.lowercased().contains($0.lowercased()) }) else { return nil }
        return """
【本地助手支持功能】
• 简单问答：你好、日期、时间等
• 文件摘要：可读取文本附件内容并给出简要摘要
• 离线兜底：云端不可用时提供最小交互能力

如需更强大的 AI 能力，请在设置中配置 API Key 并保持网络连接。
"""
    }
    
    private func extractText(from attachments: [Attachment]) -> String {
        var result = ""
        for att in attachments {
            switch att.type {
            case .text:
                if let data = att.fileData,
                   let text = String(data: data, encoding: .utf8) {
                    result += "\n[\(att.fileName)]\n\(text)\n"
                } else {
                    result += "\n[\(att.fileName)] - 文件编码无法本地解析\n"
                }
            case .pdf, .doc, .image:
                result += "\n[\(att.fileName)] - 该格式无法由本地助手解析，建议联网后使用云端模型\n"
            }
        }
        return result
    }
    
    private func summarize(attachmentsText: String, query: String) -> String {
        let snippet: String
        if attachmentsText.count > 2000 {
            let index = attachmentsText.index(attachmentsText.startIndex, offsetBy: 2000)
            snippet = String(attachmentsText[..<index]) + "……"
        } else {
            snippet = attachmentsText
        }
        
        return "【本地助手 · 文件摘要】\n查询：\(query)\n\n已识别的文本内容片段：\n\(snippet)\n\n提示：完整语义分析请连接网络并使用云端模型。"
    }
    
    private func fallbackReply(for content: String) -> String {
        if content.count > 2000 {
            return "抱歉，当前为离线模式，本地助手无法处理复杂问题。\n请尝试更简短的提问，或连接网络以使用云端 AI。"
        }
        return "（离线模式）本地助手已收到消息：\"\(content)\"，但无法进行语义理解。\n建议：\n• 检查网络连接\n• 在设置中配置 API Key\n• 提问可简化为：日期、时间、文件摘要等本地支持的类型"
    }
}

enum LocalModelError: Error, LocalizedError {
    case localModelUnavailable
    case contentTooComplex
    case unsupportedType
    
    var errorDescription: String? {
        switch self {
        case .localModelUnavailable: return "本地助手暂时不可用。"
        case .contentTooComplex: return "内容过于复杂，本地助手无法处理。"
        case .unsupportedType: return "不支持的内容类型。"
        }
    }
}
