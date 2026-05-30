import Foundation

actor DiskCache {
    private let fileManager = FileManager.default
    private let cacheURL: URL
    private let metadataURL: URL
    private let translationsURL: URL
    
    init(apiKey: String) {
        let urls = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        let base = urls[0].appendingPathComponent("LocalflowCache_\(apiKey)")
        self.cacheURL = base
        self.metadataURL = base.appendingPathComponent("metadata.json")
        self.translationsURL = base.appendingPathComponent("translations.json")
        
        if !fileManager.fileExists(atPath: cacheURL.path) {
            try? fileManager.createDirectory(at: cacheURL, withIntermediateDirectories: true)
        }
    }
    
    func save(payload: TranslationsPayload) throws {
        let encoder = JSONEncoder()
        let metaData = try encoder.encode(payload.metadata)
        let transData = try encoder.encode(payload.translations)
        
        try metaData.write(to: metadataURL)
        try transData.write(to: translationsURL)
    }
    
    func load() -> TranslationsPayload? {
        guard fileManager.fileExists(atPath: metadataURL.path),
              fileManager.fileExists(atPath: translationsURL.path) else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let metaData = try Data(contentsOf: metadataURL)
            let transData = try Data(contentsOf: translationsURL)
            
            let metadata = try decoder.decode(SyncMetadata.self, from: metaData)
            let translations = try decoder.decode([String: [String: String]].self, from: transData)
            
            return TranslationsPayload(metadata: metadata, translations: translations)
        } catch {
            return nil
        }
    }
    
    func clear() {
        try? fileManager.removeItem(at: cacheURL)
    }
    
    func loadFallbackFromBundle(fileName: String, bundle: Bundle) -> [String: [String: String]]? {
        guard let bundleURL = bundle.url(forResource: fileName, withExtension: nil) else {
            return nil
        }
        do {
            let data = try Data(contentsOf: bundleURL)
            let decoder = JSONDecoder()
            let translations = try decoder.decode([String: [String: String]].self, from: data)
            return translations
        } catch {
            print("Localflow: Error loading fallback from bundle: \(error)")
            return nil
        }
    }
}
