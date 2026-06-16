import SwiftUI

struct MessageBubbleView: View {
    let message: Message
    @EnvironmentObject var speechService: SpeechService
    
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.role == .assistant {
                Image(systemName: "brain.head.profile")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.accentColor)
                    .padding(.leading, 8)
            } else {
                Spacer()
            }
            
            VStack(alignment: message.role == .assistant ? .leading : .trailing, spacing: 4) {
                Text(message.timestamp.formattedTime())
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 4)
                
                HStack(spacing: 8) {
                    if message.role == .assistant {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(message.content)
                                .padding(12)
                                .background(Color(UIColor.systemGray5))
                                .foregroundColor(.primary)
                                .cornerRadius(16)
                                .contextMenu {
                                    contextMenuContent
                                }
                            
                            actionButtons
                                .padding(.horizontal, 4)
                        }
                    } else {
                        VStack(alignment: .trailing, spacing: 8) {
                            Text(message.content)
                                .padding(12)
                                .background(Color.accentColor)
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .contextMenu {
                                    Button(action: copyMessage) {
                                        Label("复制", systemImage: "doc.on.doc")
                                    }
                                }
                            
                            Button(action: copyMessage) {
                                Image(systemName: "doc.on.doc")
                                    .resizable()
                                    .frame(width: 16, height: 16)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 4)
                        }
                    }
                }
            }
            .padding(.vertical, 4)
            
            if message.role == .user {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .frame(width: 32, height: 32)
                    .foregroundColor(.secondary)
                    .padding(.trailing, 8)
            } else {
                Spacer()
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
    }
    
    @ViewBuilder
    private var contextMenuContent: some View {
        Button(action: copyMessage) {
            Label("复制", systemImage: "doc.on.doc")
        }
        Button(action: speakMessage) {
            Label(speechService.isSpeaking ? "停止朗读" : "朗读", systemImage: speechService.isSpeaking ? "stop.circle" : "speaker.wave.2")
        }
    }
    
    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 8) {
            Button(action: copyMessage) {
                Image(systemName: "doc.on.doc")
                    .foregroundColor(.secondary)
            }
            
            Button(action: speakMessage) {
                Image(systemName: speechService.isSpeaking ? "stop.circle" : "speaker.wave.2")
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func copyMessage() {
        UIPasteboard.general.string = message.content
    }
    
    private func speakMessage() {
        if speechService.isSpeaking {
            speechService.stop()
        } else {
            speechService.speak(text: message.content)
        }
    }
}
