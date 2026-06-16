import SwiftUI

struct ProviderSwitchBanner: View {
    @EnvironmentObject var modelScheduler: ModelScheduler
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: modelScheduler.currentProvider.isLocal ? "harddrive" : "cloud")
                .foregroundColor(modelScheduler.currentProvider.isLocal ? .orange : .blue)
            
            Text(modelScheduler.currentProvider.displayName)
                .font(.caption)
                .fontWeight(.medium)
            
            Menu {
                Button(action: {
                    modelScheduler.currentProvider = .qwenCloud
                }) {
                    Label("云端AI", systemImage: "cloud")
                }
                
                Button(action: {
                    modelScheduler.currentProvider = .iosLocal
                }) {
                    Label("本地助手", systemImage: "harddrive")
                }
            } label: {
                Image(systemName: "arrow.up.arrow.down.circle")
                    .foregroundColor(.accentColor)
            }
        }
        .padding(8)
        .background(Color(UIColor.systemGray5))
        .cornerRadius(8)
    }
}
