import SwiftUI
import UIKit

struct ExportPanelView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var conversationStore: ConversationStore
    
    @State private var shareText: String = ""
    @State private var showShareSheet: Bool = false
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("选择要导出的对话")) {
                    if conversationStore.conversations.isEmpty {
                        HStack {
                            Image(systemName: "tray")
                                .foregroundColor(.secondary)
                            Text("暂无对话可导出")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    } else {
                        ForEach(conversationStore.conversations) { conversation in
                            Button(action: { exportConversation(conversation) }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "doc.text")
                                        .foregroundColor(.accentColor)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(conversation.title)
                                            .font(.headline)
                                            .lineLimit(1)
                                            .foregroundColor(.primary)
                                        
                                        Text("\(conversation.messageCount) 条消息")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "square.and.arrow.up")
                                        .foregroundColor(.accentColor)
                                }
                                .padding(4)
                            }
                        }
                    }
                }
                
                Section(header: Text("批量操作")) {
                    Button(action: exportAllAsMarkdown) {
                        HStack {
                            Image(systemName: "doc.plaintext")
                                .foregroundColor(.blue)
                            Text("导出全部为 Markdown")
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(4)
                    }
                    .disabled(conversationStore.conversations.isEmpty)
                    
                    Button(action: exportAllAsText) {
                        HStack {
                            Image(systemName: "doc.text")
                                .foregroundColor(.green)
                            Text("导出全部为纯文本")
                                .foregroundColor(.primary)
                            Spacer()
                        }
                        .padding(4)
                    }
                    .disabled(conversationStore.conversations.isEmpty)
                }
                
                Section(header: Text("导出位置")) {
                    HStack {
                        Image(systemName: "folder")
                            .foregroundColor(.secondary)
                        Text("导出到应用的文档目录")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .padding(4)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("导出对话")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成", action: { dismiss() })
                }
            }
            .sheet(isPresented: $showShareSheet) {
                ActivityView(activityItems: [shareText], applicationActivities: nil)
            }
        }
    }
    
    private func exportConversation(_ conversation: Conversation) {
        let exportService = ExportService()
        if let url = exportService.exportConversation(conversation, format: .markdown) {
            shareText = try! String(contentsOf: url, encoding: .utf8)
            showShareSheet = true
        }
    }
    
    private func exportAllAsMarkdown() {
        let exportService = ExportService()
        for conversation in conversationStore.conversations {
            _ = exportService.exportConversation(conversation, format: .markdown)
        }
        let alert = UIAlertController(title: "导出完成", message: "所有对话已导出到文档目录（.md 格式）", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好的", style: .default))
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(alert, animated: true)
        }
    }
    
    private func exportAllAsText() {
        let exportService = ExportService()
        for conversation in conversationStore.conversations {
            _ = exportService.exportConversation(conversation, format: .text)
        }
        let alert = UIAlertController(title: "导出完成", message: "所有对话已导出到文档目录（.txt 格式）", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "好的", style: .default))
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(alert, animated: true)
        }
    }
}
