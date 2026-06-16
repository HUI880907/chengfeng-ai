import SwiftUI

struct AttachmentPickerView: View {
    let onSelectText: () -> Void
    let onSelectImage: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("选择文件类型")) {
                    Button(action: onSelectText) {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.text")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("文本文件")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("支持 .txt, .md, .json 等")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(action: onSelectImage) {
                        HStack(spacing: 12) {
                            Image(systemName: "photo.fill")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.green)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("图片")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("支持 .jpg, .png, .gif 等")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(action: onSelectText) {
                        HStack(spacing: 12) {
                            Image(systemName: "doc.fill")
                                .resizable()
                                .frame(width: 40, height: 40)
                                .foregroundColor(.red)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PDF文件")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("支持 .pdf")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .listStyle(.grouped)
            .navigationTitle("选择附件")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完成", action: onCancel)
                }
            }
        }
    }
}
