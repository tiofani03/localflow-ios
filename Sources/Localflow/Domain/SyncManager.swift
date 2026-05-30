import Foundation
import Combine

class SyncManager: @unchecked Sendable {
    private let config: LocalflowConfig
    private let api: LocalflowApi
    private let memoryCache: MemoryCache
    private let diskCache: DiskCache
    private let languageResolver: LanguageResolver
    
    private var syncTask: Task<Void, Never>?
    private var timer: Timer?
    private var eTag: String?
    
    @Published private(set) var metadata: SyncMetadata?
    
    let onTranslationsChanged = PassthroughSubject<Void, Never>()
    
    init(
        config: LocalflowConfig,
        api: LocalflowApi,
        memoryCache: MemoryCache,
        diskCache: DiskCache,
        languageResolver: LanguageResolver
    ) {
        self.config = config
        self.api = api
        self.memoryCache = memoryCache
        self.diskCache = diskCache
        self.languageResolver = languageResolver
        
        loadFromDisk()
        
        if config.enableAutoSync {
            startPeriodicSync()
        }
    }
    
    private func loadFromDisk() {
        Task {
            if let payload = await diskCache.load() {
                await memoryCache.setTranslations(payload.translations)
                metadata = payload.metadata
                onTranslationsChanged.send()
            }
        }
    }
    
    func sync(force: Bool) async {
        let currentETag = force ? nil : eTag
        
        do {
            let result = try await api.fetchTranslations(eTag: currentETag)
            
            if let newETag = result.newETag {
                self.eTag = newETag
            }
            
            if let payload = result.payload {
                try await diskCache.save(payload: payload)
                await memoryCache.setTranslations(payload.translations)
                self.metadata = payload.metadata
                onTranslationsChanged.send()
            }
        } catch {
            if config.logLevel != .none {
                print("Localflow Sync Error: \(error.localizedDescription)")
            }
        }
    }
    
    private func startPeriodicSync() {
        timer?.invalidate()
        let interval = config.syncIntervalMs / 1000.0
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.syncTask = Task {
                await self.sync(force: false)
            }
        }
    }
    
    func shutdown() {
        timer?.invalidate()
        syncTask?.cancel()
    }
}
