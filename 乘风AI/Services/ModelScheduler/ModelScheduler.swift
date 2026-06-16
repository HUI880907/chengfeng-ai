import Foundation
import Combine
import Network

class ModelScheduler: ObservableObject {
    @Published var currentProvider: ModelProviderType
    @Published var isLoading: Bool = false
    @Published var lastError: String? = nil
    @Published var providerSwitched: Bool = false
    
    let apiClient: QwenAPIClient
    let localModel: IOSLocalModelService
    
    private var settingsStore: SettingsStore?
    
    private let monitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.chengfeng.modelScheduler")
    private var currentPath: NWPath?
    private var currentTask: Task<Void, Never>?
    private var cancellables: Set<AnyCancellable> = []
    
    private let tokenThreshold: Int = 32000
    
    init(currentProvider: ModelProviderType = .qwenCloud, apiClient: QwenAPIClient, localModel: IOSLocalModelService) {
        self.currentProvider = currentProvider
        self.apiClient = apiClient
        self.localModel = localModel
        
        monitor.start(queue: monitorQueue)
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.currentPath = path
            }
        }
    }
    
    func configure(with settingsStore: SettingsStore) {
        self.settingsStore = settingsStore
        
        settingsStore.$settings
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newSettings in
                self?.handleSettingsChange(newSettings)
            }
            .store(in: &cancellables)
        
        let initialProvider = resolveInitialProvider(from: settingsStore.settings)
        currentProvider = initialProvider
    }
    
    private func resolveInitialProvider(from settings: AppSettings) -> ModelProviderType {
        switch settings.aiModeStrategy {
        case .forceCloud:
            return .qwenCloud
        case .forceLocal:
            return .iosLocal
        case .auto:
            if !settings.apiKey.trimmingCharacters(in: .whitespaces).isEmpty {
                return .qwenCloud
            } else {
                return .iosLocal
            }
        }
    }
    
    private func handleSettingsChange(_ settings: AppSettings) {
        let newProvider = resolveInitialProvider(from: settings)
        if newProvider != currentProvider {
            switchProvider(to: newProvider)
        }
    }
    
    deinit {
        monitor.cancel()
        currentTask?.cancel()
    }
    
    func sendToModel(messages: [Message], completion: @escaping (Result<String, Error>) -> Void) {
        providerSwitched = false
        lastError = nil
        isLoading = true
        
        currentTask?.cancel()
        currentTask = Task { [weak self] in
            guard let self = self else { return }
            
            defer {
                DispatchQueue.main.async {
                    self.isLoading = false
                }
            }
            
            if Task.isCancelled { return }
            
            let strategy = self.settingsStore?.settings.aiModeStrategy ?? .auto
            
            switch strategy {
            case .forceLocal:
                await self.runLocal(messages: messages, completion: completion)
                return
                
            case .forceCloud:
                let networkAvailable = self.checkNetworkAvailability()
                if !networkAvailable {
                    DispatchQueue.main.async {
                        self.lastError = "已强制使用云端模式，但当前网络不可用。请检查网络或改为其他模式。"
                    }
                    completion(.failure(QwenAPIError.networkError))
                    return
                }
                
                if self.apiClient.apiKey.trimmingCharacters(in: .whitespaces).isEmpty {
                    DispatchQueue.main.async {
                        self.lastError = "已强制使用云端模式，但未配置有效的 API Key。请在设置中添加 API Key。"
                    }
                    completion(.failure(QwenAPIError.apiKeyMissing))
                    return
                }
                
                do {
                    let text = try await self.apiClient.sendMessageAsync(messages: messages)
                    if Task.isCancelled { return }
                    completion(.success(text))
                    return
                } catch {
                    if Task.isCancelled { return }
                    DispatchQueue.main.async {
                        self.lastError = error.localizedDescription
                    }
                    completion(.failure(error))
                    return
                }
                
            case .auto:
                let allAttachments = self.collectAttachments(from: messages)
                if self.shouldUseLocalModel(for: allAttachments) {
                    self.switchProvider(to: .iosLocal)
                    await self.runLocal(messages: messages, completion: completion)
                    return
                }
                
                let networkAvailable = self.checkNetworkAvailability()
                let tokenOK = !self.isTokenExceeded(in: messages)
                let apiKeyOK = !self.apiClient.apiKey.trimmingCharacters(in: .whitespaces).isEmpty
                
                let canUseCloud = networkAvailable && tokenOK && apiKeyOK
                
                if canUseCloud {
                    self.switchProvider(to: .qwenCloud)
                    
                    do {
                        let text = try await self.apiClient.sendMessageAsync(messages: messages)
                        
                        if Task.isCancelled { return }
                        completion(.success(text))
                        return
                    } catch {
                        self.switchProvider(to: .iosLocal)
                        await self.runLocal(messages: messages, completion: completion)
                        return
                    }
                } else {
                    self.switchProvider(to: .iosLocal)
                    await self.runLocal(messages: messages, completion: completion)
                    return
                }
            }
        }
    }
    
    func checkNetworkAvailability() -> Bool {
        if let path = currentPath {
            return path.status == .satisfied
        }
        return false
    }
    
    func shouldUseLocalModel(for attachments: [Attachment]) -> Bool {
        if attachments.isEmpty { return false }
        let count = attachments.count
        let totalSize = attachments.reduce(Int64(0)) { $0 + $1.size }
        let sizeMB = Double(totalSize) / (1024.0 * 1024.0)
        return count > 10 || sizeMB > 50.0
    }
    
    func cancelCurrentRequest() {
        currentTask?.cancel()
        currentTask = nil
        isLoading = false
    }
    
    private func switchProvider(to provider: ModelProviderType) {
        if currentProvider != provider {
            DispatchQueue.main.async {
                self.currentProvider = provider
                self.providerSwitched = true
            }
        }
    }
    
    private func collectAttachments(from messages: [Message]) -> [Attachment] {
        return messages.compactMap { $0.attachments }.flatMap { $0 }
    }
    
    private func isTokenExceeded(in messages: [Message]) -> Bool {
        let totalChars = messages.reduce(0) { $0 + $1.content.count }
        let estimatedTokens = Int(Double(totalChars) * 0.7)
        return estimatedTokens > tokenThreshold
    }
    
    private func runLocal(messages: [Message], completion: @escaping (Result<String, Error>) -> Void) async {
        do {
            let lastContent = messages.last?.content ?? ""
            let text = try await localModel.sendMessage(lastContent, context: messages)
            if Task.isCancelled { return }
            completion(.success(text))
        } catch {
            if Task.isCancelled { return }
            DispatchQueue.main.async {
                self.lastError = error.localizedDescription
            }
            completion(.failure(error))
        }
    }
    
    func updateAPIKey(_ newKey: String) {
        apiClient.apiKey = newKey
    }
    
    func changeMode(_ mode: AIModeStrategy) {
        settingsStore?.settings.aiModeStrategy = mode
    }
}
