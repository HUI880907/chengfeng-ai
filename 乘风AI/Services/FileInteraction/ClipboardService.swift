import Foundation
import UIKit
import Combine

class ClipboardService: ObservableObject {
    @Published var clipboardContent: String = ""
    @Published var hasNewContent: Bool = false
    
    private var pasteboardObserver: Any?
    private var lastContent: String = ""
    
    init() {
        clipboardContent = UIPasteboard.general.string ?? ""
        lastContent = clipboardContent
        
        pasteboardObserver = NotificationCenter.default.addObserver(
            forName: UIPasteboard.changedNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.updateClipboard()
        }
    }
    
    deinit {
        if let observer = pasteboardObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    private func updateClipboard() {
        let newContent = UIPasteboard.general.string ?? ""
        if newContent != lastContent && !newContent.isEmpty {
            clipboardContent = newContent
            lastContent = newContent
            hasNewContent = true
        }
    }
    
    func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
        lastContent = text
        clipboardContent = text
    }
    
    func acknowledgeNewContent() {
        hasNewContent = false
    }
    
    func clear() {
        UIPasteboard.general.string = ""
        clipboardContent = ""
        lastContent = ""
        hasNewContent = false
    }
}
