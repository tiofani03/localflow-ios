import Foundation
import Combine

class TranslationProvider {
    private let memoryCache: MemoryCache
    
    @Published private(set) var currentLanguage: String
    @Published private(set) var activeTranslations: [String: String] = [:]
    
    init(memoryCache: MemoryCache, defaultLanguage: String) {
        self.memoryCache = memoryCache
        self.currentLanguage = defaultLanguage
    }
    
    func setLanguage(_ code: String) async {
        currentLanguage = code
        activeTranslations = await memoryCache.getTranslations(for: code)
    }
    
    func getString(_ key: String) async -> String {
        let val = await memoryCache.getString(key: key, language: currentLanguage)
        return val ?? key
    }
    
    func getString(_ key: String, language: String) async -> String {
        let val = await memoryCache.getString(key: key, language: language)
        return val ?? key
    }
    
    func getTranslationsForLanguage(_ code: String) async -> [String: String] {
        return await memoryCache.getTranslations(for: code)
    }
}
