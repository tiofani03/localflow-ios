import Foundation

public struct LocalflowConfig {
    public let apiKey: String
    public let baseUrl: URL
    public let defaultLanguage: String
    public let syncIntervalMs: TimeInterval
    public let enableAutoSync: Bool
    public let connectTimeoutMs: TimeInterval
    public let readTimeoutMs: TimeInterval
    public let logLevel: LogLevel
    public let fallbackFileName: String?
    public let fallbackBundle: Bundle
    
    public enum LogLevel {
        case none
        case basic
        case verbose
    }
    
    public init(
        apiKey: String,
        baseUrl: String,
        defaultLanguage: String = "en",
        syncIntervalMs: TimeInterval = 300_000,
        enableAutoSync: Bool = true,
        connectTimeoutMs: TimeInterval = 30_000,
        readTimeoutMs: TimeInterval = 30_000,
        logLevel: LogLevel = .none,
        fallbackFileName: String? = nil,
        fallbackBundle: Bundle = .main
    ) throws {
        guard apiKey.hasPrefix("loc_live_") else {
            throw LocalflowError.configurationError("API key must start with 'loc_live_'")
        }
        guard let url = URL(string: baseUrl) else {
            throw LocalflowError.configurationError("Invalid base URL")
        }
        
        self.apiKey = apiKey
        self.baseUrl = url
        self.defaultLanguage = defaultLanguage.lowercased()
        self.syncIntervalMs = max(60_000, syncIntervalMs)
        self.enableAutoSync = enableAutoSync
        self.connectTimeoutMs = max(0, connectTimeoutMs)
        self.readTimeoutMs = max(0, readTimeoutMs)
        self.logLevel = logLevel
        self.fallbackFileName = fallbackFileName
        self.fallbackBundle = fallbackBundle
    }
}
