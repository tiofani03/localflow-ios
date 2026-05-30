import Foundation

class LanguageResolver {
    let defaultLanguage: String
    
    init(defaultLanguage: String) {
        self.defaultLanguage = defaultLanguage
    }
    
    func resolve(explicitCode: String?, availableLanguages: [LanguageInfo]) -> String {
        if let explicit = explicitCode, !explicit.isEmpty {
            if availableLanguages.contains(where: { $0.code == explicit }) {
                return explicit
            }
        }
        
        let systemLang = Locale.current.languageCode ?? "en"
        if availableLanguages.contains(where: { $0.code == systemLang }) {
            return systemLang
        }
        
        return defaultLanguage
    }
}
