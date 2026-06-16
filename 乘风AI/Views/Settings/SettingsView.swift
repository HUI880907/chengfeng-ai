import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var settingsStore: SettingsStore
    @EnvironmentObject var tokenUsageMonitor: TokenUsageMonitor
    @EnvironmentObject var modelScheduler: ModelScheduler
    
    @State private var apiKey: String = ""
    @State private var showApiKey: Bool = false
    @State private var speechRate: Double = 0.5
    @State private var speechPitch: Double = 1.0
    @State private var aiMode: AIModeStrategy = .auto
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("AI 模式选择")) {
                    Picker("AI 模式", selection: $aiMode) {
                        ForEach(AIModeStrategy.allCases, id: \.self) { mode in
                            HStack(spacing: 8) {
                                Image(systemName: modeIcon(for: mode))
                                    .foregroundColor(modeColor(for: mode))
                                Text(mode.displayName)
                            }
                            .tag(mode)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.vertical, 4)
                    
                    Text(aiMode.description)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                    
                    HStack {
                        Image(systemName: modelScheduler.currentProvider.isLocal ? "harddrive" : "cloud")
                            .foregroundColor(modelScheduler.currentProvider.isLocal ? .orange : .blue)
                        Text("当前正在使用：\(modelScheduler.currentProvider.displayName)")
                            .font(.subheadline)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    
                    if let error = modelScheduler.lastError {
                        HStack {
                            Image(systemName: "exclamationmark.triangle")
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("云端 AI 配置")) {
                    HStack(spacing: 8) {
                        Text("API Key")
                        Spacer()
                        
                        ZStack(alignment: .trailing) {
                            if showApiKey {
                                TextField("请输入 API Key", text: $apiKey, axis: .vertical)
                                    .textFieldStyle(.roundedBorder)
                                    .lineLimit(1...3)
                                    .frame(width: 200)
                            } else {
                                Text(apiKey.isEmpty ? "未配置" : maskString(apiKey))
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Button(action: { showApiKey.toggle() }) {
                                Image(systemName: showApiKey ? "eye.slash" : "eye")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    
                    if aiMode == .forceCloud && apiKey.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle")
                                .foregroundColor(.red)
                            Text("警告：强制云端模式需要有效的 API Key")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text("语音设置")) {
                    HStack {
                        Text("语速")
                        Spacer()
                        Slider(value: $speechRate, in: 0.1...2.0, step: 0.1)
                            .frame(width: 150)
                        Text(String(format: "%.1fx", speechRate))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 40, alignment: .trailing)
                    }
                    
                    HStack {
                        Text("音调")
                        Spacer()
                        Slider(value: $speechPitch, in: 0.5...2.0, step: 0.1)
                            .frame(width: 150)
                        Text(String(format: "%.1fx", speechPitch))
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 40, alignment: .trailing)
                    }
                    
                    HStack {
                        Text("语言")
                        Spacer()
                        Text("中文（简体）")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("Token 使用情况")) {
                    HStack {
                        Text("本月消耗")
                        Spacer()
                        Text(tokenUsageMonitor.formattedTokenCount(tokenUsageMonitor.monthlyTokens))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("今日消耗")
                        Spacer()
                        Text(tokenUsageMonitor.formattedTokenCount(tokenUsageMonitor.todayTokens))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("总消耗")
                        Spacer()
                        Text(tokenUsageMonitor.formattedTokenCount(tokenUsageMonitor.totalTokens))
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("预估费用")
                        Spacer()
                        Text(tokenUsageMonitor.formatCost(tokenUsageMonitor.estimateCost(tokens: tokenUsageMonitor.monthlyTokens)))
                            .foregroundColor(.secondary)
                    }
                    
                    Button(action: { tokenUsageMonitor.reset() }) {
                        Text("重置统计")
                            .foregroundColor(.red)
                    }
                }
                
                Section(header: Text("外观")) {
                    HStack {
                        Text("主题")
                        Spacer()
                        Text("跟随系统")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section(header: Text("关于")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text(Bundle.main.appVersion)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("应用名称")
                        Spacer()
                        Text(Bundle.main.appName)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Bundle ID")
                        Spacer()
                        Text(Bundle.main.bundleIdentifier)
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消", action: { dismiss() })
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存", action: saveSettings)
                }
            }
            .onAppear {
                apiKey = settingsStore.settings.apiKey
                speechRate = settingsStore.settings.speechRate
                speechPitch = settingsStore.settings.speechPitch
                aiMode = settingsStore.settings.aiModeStrategy
            }
        }
    }
    
    private func saveSettings() {
        settingsStore.settings.apiKey = apiKey
        settingsStore.settings.speechRate = speechRate
        settingsStore.settings.speechPitch = speechPitch
        settingsStore.settings.aiModeStrategy = aiMode
        
        modelScheduler.updateAPIKey(apiKey)
        dismiss()
    }
    
    private func maskString(_ s: String) -> String {
        if s.count < 8 {
            return String(repeating: "*", count: s.count)
        }
        let prefix = String(s.prefix(4))
        let suffix = String(s.suffix(4))
        return "\(prefix)...\(suffix)"
    }
    
    private func modeIcon(for mode: AIModeStrategy) -> String {
        switch mode {
        case .auto: return "arrow.left.arrow.right"
        case .forceCloud: return "cloud"
        case .forceLocal: return "harddrive"
        }
    }
    
    private func modeColor(for mode: AIModeStrategy) -> Color {
        switch mode {
        case .auto: return .purple
        case .forceCloud: return .blue
        case .forceLocal: return .orange
        }
    }
}
