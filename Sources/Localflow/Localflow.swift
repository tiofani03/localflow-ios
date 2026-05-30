import Foundation
import Combine

/// Main Entry Point for Locaflow localization SDK.
/// This is a thread-safe singleton object.
public class Localflow: @unchecked Sendable {
    
    public static let shared = Localflow()
    
    private var config: LocalflowConfig?
    private var memoryCache: MemoryCache?
    private var diskCache: DiskCache?
    private var api: LocalflowApiImpl?
    private var languageResolver: LanguageResolver?
    private var translationProvider: TranslationProvider?
    private var syncManager: SyncManager?
    
    private var cancellables = Set<AnyCancellable>()
    
    private var initialized = false
    private let initializationLock = NSLock()
    
    private init() {}
    
    /// Initializes the Locaflow SDK with the given config.
    public func initialize(config: LocalflowConfig) {
        initializationLock.lock()
        defer { initializationLock.unlock() }
        
        if initialized { return }
        
        self.config = config
        
        let memCache = MemoryCache()
        self.memoryCache = memCache
        
        let dCache = DiskCache(apiKey: config.apiKey)
        self.diskCache = dCache
        
        let apiImpl = LocalflowApiImpl(config: config)
        self.api = apiImpl
        
        let resolver = LanguageResolver(defaultLanguage: config.defaultLanguage)
        self.languageResolver = resolver
        
        let provider = TranslationProvider(memoryCache: memCache, defaultLanguage: config.defaultLanguage)
        self.translationProvider = provider
        
        let sync = SyncManager(
            config: config,
            api: apiImpl,
            memoryCache: memCache,
            diskCache: dCache,
            languageResolver: resolver
        )
        self.syncManager = sync
        
        sync.onTranslationsChanged
            .sink { [weak self] _ in
                guard let self = self else { return }
                Task {
                    await self.resolveAndSetBestLanguage()
                }
            }
            .store(in: &cancellables)
        
        initialized = true
        
        Task {
            await resolveAndSetBestLanguage()
        }
    }
    
    public var isInitialized: Bool {
        initializationLock.lock()
        defer { initializationLock.unlock() }
        return initialized
    }
    
    private func requireInitialized() throws {
        if !isInitialized {
            throw LocalflowError.notInitialized
        }
    }
    
    private func resolveAndSetBestLanguage() async {
        guard let syncManager = syncManager,
              let resolver = languageResolver,
              let provider = translationProvider else { return }
        
        let meta = syncManager.metadata
        let currentLang = provider.currentLanguage
        
        let resolved = resolver.resolve(
            explicitCode: currentLang,
            availableLanguages: meta?.availableLanguages ?? []
        )
        await provider.setLanguage(resolved)
    }
    
    /// Get translated text for the specified key in the currently active language.
    public func getString(_ key: String) async throws -> String {
        try requireInitialized()
        return await translationProvider?.getString(key) ?? key
    }
    
    /// Get translated text for the specified key in a specific language.
    public func getString(_ key: String, language: String) async throws -> String {
        try requireInitialized()
        return await translationProvider?.getString(key, language: language) ?? key
    }
    
    /// Get translated text formatted with arguments
    public func getString(_ key: String, arguments: CVarArg...) async throws -> String {
        let raw = try await getString(key)
        return String(format: raw, arguments: arguments)
    }
    
    /// Get translated text replacing {placeholder} values with namedArgs.
    public func getString(_ key: String, namedArgs: [String: Any]) async throws -> String {
        var raw = try await getString(key)
        if !namedArgs.isEmpty {
            for (k, v) in namedArgs {
                raw = raw.replacingOccurrences(of: "{\(k)}", with: "\(v)")
            }
        }
        return raw
    }
    
    /// Sets the active language code explicitly (e.g. "id" or "en").
    public func setLanguage(_ code: String) async throws {
        try requireInitialized()
        await translationProvider?.setLanguage(code)
        syncManager?.onTranslationsChanged.send()
    }
    
    /// Get the currently active language code.
    public func getCurrentLanguage() throws -> String {
        try requireInitialized()
        return translationProvider?.currentLanguage ?? config?.defaultLanguage ?? "en"
    }
    
    /// Get the list of all available languages fetched from the server.
    public func getAvailableLanguages() throws -> [LanguageInfo] {
        try requireInitialized()
        return syncManager?.metadata?.availableLanguages ?? []
    }
    
    /// Returns a map of all translations loaded for a specific language code.
    public func getAllTranslations(language: String) async throws -> [String: String] {
        try requireInitialized()
        return await translationProvider?.getTranslationsForLanguage(language) ?? [:]
    }
    
    /// Triggers a manual background synchronization check with the server.
    public func sync() async throws {
        try requireInitialized()
        await syncManager?.sync(force: false)
    }
    
    /// Forcefully re-downloads all project localizations.
    public func forceSync() async throws {
        try requireInitialized()
        await syncManager?.sync(force: true)
    }
    
    /// Expose a publisher of the active language's translation map.
    public func observeTranslations() throws -> AnyPublisher<[String: String], Never> {
        try requireInitialized()
        guard let provider = translationProvider else {
            return Empty().eraseToAnyPublisher()
        }
        return provider.$activeTranslations.eraseToAnyPublisher()
    }
    
    /// Expose a publisher of the active language code.
    public func observeLanguage() throws -> AnyPublisher<String, Never> {
        try requireInitialized()
        guard let provider = translationProvider else {
            return Empty().eraseToAnyPublisher()
        }
        return provider.$currentLanguage.eraseToAnyPublisher()
    }
    
    /// Expose a publisher of the available languages list.
    public func observeAvailableLanguages() throws -> AnyPublisher<[LanguageInfo], Never> {
        try requireInitialized()
        guard let sync = syncManager else {
            return Empty().eraseToAnyPublisher()
        }
        return sync.$metadata
            .map { $0?.availableLanguages ?? [] }
            .eraseToAnyPublisher()
    }
    
    public func getVersion() throws -> Int? {
        try requireInitialized()
        return syncManager?.metadata?.version
    }
    
    public func clearCache() async throws {
        try requireInitialized()
        syncManager?.shutdown()
        
        resetInitializationState()
        
        await diskCache?.clear()
        await memoryCache?.clear()
        
        if let config = config {
            initialize(config: config)
        }
    }
    
    public func shutdown() {
        initializationLock.lock()
        defer { initializationLock.unlock() }
        
        if !initialized { return }
        syncManager?.shutdown()
        Task {
            await memoryCache?.clear()
        }
        cancellables.removeAll()
        initialized = false
        
        config = nil
        memoryCache = nil
        diskCache = nil
        api = nil
        languageResolver = nil
        translationProvider = nil
        syncManager = nil
    }
    
    private func resetInitializationState() {
        initializationLock.lock()
        initialized = false
        initializationLock.unlock()
    }
}
