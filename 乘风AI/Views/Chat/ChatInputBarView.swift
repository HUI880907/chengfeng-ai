import SwiftUI

struct ChatInputBarView: View {
    @Binding var text: String
    @Binding var isSending: Bool
    let onSend: () async -> Void
    let onAttachment: () -> Void
    let onImage: () -> Void
    
    @State private var showAttachmentOptions: Bool = false
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 8) {
                Button(action: { showAttachmentOptions.toggle() }) {
                    Image(systemName: "paperclip")
                        .resizable()
                        .frame(width: 22, height: 22)
                        .foregroundColor(.secondary)
                        .padding(8)
                }
                .sheet(isPresented: $showAttachmentOptions) {
                    AttachmentPickerView(
                        onSelectText: {
                            showAttachmentOptions = false
                            onAttachment()
                        },
                        onSelectImage: {
                            showAttachmentOptions = false
                            onImage()
                        },
                        onCancel: { showAttachmentOptions = false }
                    )
                }
                
                ZStack(alignment: .trailing) {
                    TextField("输入消息...", text: $text, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...6)
                        .padding(.vertical, 8)
                        .focused($isFocused)
                    
                    if !text.isEmpty {
                        Button(action: { text = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .resizable()
                                .frame(width: 18, height: 18)
                                .foregroundColor(.secondary)
                                .padding(.trailing, 8)
                        }
                    }
                }
                
                if isSending {
                    Button(action: { }) {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .frame(width: 44, height: 44)
                    }
                } else {
                    Button(action: sendTapped) {
                        Image(systemName: "paperplane.fill")
                            .resizable()
                            .frame(width: 20, height: 20)
                            .padding(12)
                            .background(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray : Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(22)
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .padding(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))
        }
        .background(Color(UIColor.systemBackground))
    }
    
    private func sendTapped() {
        Task {
            await onSend()
        }
    }
}
