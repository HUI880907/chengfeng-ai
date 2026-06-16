import Foundation

enum AttachmentType: String, Codable, CaseIterable {
    case text
    case pdf
    case doc
    case image
    
    var displayName: String {
        switch self {
        case .text: return "文本文件"
        case .pdf: return "PDF文件"
        case .doc: return "文档"
        case .image: return "图片"
        }
    }
    
    var iconName: String {
        switch self {
        case .text: return "doc.text"
        case .pdf: return "doc.fill"
        case .doc: return "doc.text.fill"
        case .image: return "photo.fill"
        }
    }
}

struct Attachment: Identifiable, Codable, Equatable {
    let id: String
    let fileName: String
    let type: AttachmentType
    let size: Int64
    var fileData: Data?
    
    init(id: String = UUID().uuidString, fileName: String, type: AttachmentType, size: Int64, fileData: Data? = nil) {
        self.id = id
        self.fileName = fileName
        self.type = type
        self.size = size
        self.fileData = fileData
    }
}
