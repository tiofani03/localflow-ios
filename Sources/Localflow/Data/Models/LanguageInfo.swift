import Foundation

public struct LanguageInfo: Codable, Equatable, Hashable, Sendable {
    public let code: String
    public let name: String
    
    public init(code: String, name: String) {
        self.code = code
        self.name = name
    }
}

struct SyncMetadata: Codable, Equatable, Sendable {
    let version: Int
    let checksum: String
    let defaultLanguage: String
    let availableLanguages: [LanguageInfo]
    let timestamp: Date
}

struct TranslationsPayload: Codable, Sendable {
    let metadata: SyncMetadata
    let translations: [String: [String: String]] // [LanguageCode: [Key: Value]]
}
