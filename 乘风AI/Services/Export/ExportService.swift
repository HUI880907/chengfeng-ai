import Foundation

class ExportService {
    func exportConversation(_ conversation: Conversation, format: ExportFormat) -> URL? {
        let fileName = "\(conversation.title).\(format.rawValue)"
        let safeFileName = sanitizeFileName(fileName)
        
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileURL = documents.appendingPathComponent(safeFileName)
        
        do {
            let content: String
            switch format {
            case .markdown:
                content = generateMarkdown(conversation)
            case .text:
                content = generateText(conversation)
            }
            
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("[ExportService] Export failed: \(error.localizedDescription)")
            return nil
        }
    }
    
    private func generateMarkdown(_ conversation: Conversation) -> String {
        var md = "# \(conversation.title)\n\n"
        md += "创建时间: \(formatDate(conversation.createdAt))\n"
        md += "更新时间: \(formatDate(conversation.updatedAt))\n\n"
        md += "---\n\n"
        
        for message in conversation.messages {
            let role = message.role == .user ? "用户" : "AI助手"
            md += "**[\(role)]** \(formatTime(message.timestamp))\n\n"
            md += "\(message.content)\n\n"
            if let attachments = message.attachments, !attachments.isEmpty {
                md += "*附件：\(attachments.map { $0.fileName }.joined(separator: ", "))*\n\n"
            }
        }
        
        return md
    }
    
    private func generateText(_ conversation: Conversation) -> String {
        var text = "\(conversation.title)\n"
        text += "================================\n"
        text += "创建时间: \(formatDate(conversation.createdAt))\n"
        text += "更新时间: \(formatDate(conversation.updatedAt))\n"
        text += "================================\n\n"
        
        for message in conversation.messages {
            let role = message.role == .user ? "用户" : "AI助手"
            text += "[\(role)] \(formatTime(message.timestamp))\n"
            text += "\(message.content)\n\n"
            if let attachments = message.attachments, !attachments.isEmpty {
                text += "附件：\(attachments.map { $0.fileName }.joined(separator: ", "))\n\n"
            }
        }
        
        return text
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm:ss"
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm:ss"
        return formatter.string(from: date)
    }
    
    private func formatSize(_ bytes: Int64) -> String {
        if bytes < 1024 {
            return "\(bytes) B"
        } else if bytes < 1024 * 1024 {
            return String(format: "%.2f KB", Double(bytes) / 1024.0)
        } else {
            return String(format: "%.2f MB", Double(bytes) / (1024.0 * 1024.0))
        }
    }
    
    func exportAllConversations(_ conversations: [Conversation], format: ExportFormat) -> [URL] {
        var urls: [URL] = []
        for conv in conversations {
            if let url = exportConversation(conv, format: format) {
                urls.append(url)
            }
        }
        return urls
    }
    
    private func sanitizeFileName(_ fileName: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: "/\\:*?\"<>|%")
        let components = fileName.components(separatedBy: invalidCharacters)
        let sanitized = components.joined(separator: "_")
        
        if sanitized.isEmpty {
            return "untitled"
        }
        
        if sanitized.count > 255 {
            return String(sanitized.prefix(255))
        }
        
        return sanitized
    }
}

enum ExportFormat: String, CaseIterable {
    case markdown = "md"
    case text = "txt"
    
    var displayName: String {
        switch self {
        case .markdown: return "Markdown"
        case .text: return "纯文本"
        }
    }
    
    var iconName: String {
        switch self {
        case .markdown: return "doc.text"
        case .text: return "doc.plaintext"
        }
    }
}
