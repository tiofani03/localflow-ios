import Foundation

actor MemoryCache {
    private var translations: [String: [String: String]] = [:]
    
    func setTranslations(_ translations: [String: [String: String]]) {
        self.translations = translations
    }
    
    func getTranslations(for language: String) -> [String: String] {
        return translations[language] ?? [:]
    }
    
    func getString(key: String, language: String) -> String? {
        return translations[language]?[key]
    }
    
    func clear() {
        translations.removeAll()
    }
}
