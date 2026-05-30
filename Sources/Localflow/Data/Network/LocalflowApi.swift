import Foundation

protocol LocalflowApi {
    func fetchTranslations(eTag: String?) async throws -> (payload: TranslationsPayload?, newETag: String?)
}

class LocalflowApiImpl: LocalflowApi {
    private let config: LocalflowConfig
    private let session: URLSession
    
    init(config: LocalflowConfig) {
        self.config = config
        
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = config.connectTimeoutMs / 1000.0
        sessionConfig.timeoutIntervalForResource = config.readTimeoutMs / 1000.0
        sessionConfig.requestCachePolicy = .reloadIgnoringLocalCacheData
        sessionConfig.urlCache = nil
        self.session = URLSession(configuration: sessionConfig)
    }
    
    func fetchTranslations(eTag: String?) async throws -> (payload: TranslationsPayload?, newETag: String?) {
        let endpoint = config.baseUrl
            .appendingPathComponent("api")
            .appendingPathComponent("mobile")
            .appendingPathComponent("v1")
            .appendingPathComponent("projects")
            .appendingPathComponent(config.apiKey)
            .appendingPathComponent("localizations")
        var request = URLRequest(url: endpoint)
        
        if let eTag = eTag {
            request.setValue(eTag, forHTTPHeaderField: "If-None-Match")
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            print("LocalflowApi: Invalid response type")
            throw LocalflowError.networkError(NSError(domain: "Invalid Response", code: -1))
        }
        
        print("LocalflowApi: Received response with status code \\(httpResponse.statusCode)")
        
        if httpResponse.statusCode == 304 {
            print("LocalflowApi: Returning Not Modified (304)")
            return (nil, eTag) // Not modified
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "none"
            print("LocalflowApi: Error status code \(httpResponse.statusCode). Body: \(body)")
            throw LocalflowError.apiError(statusCode: httpResponse.statusCode, message: "Failed to fetch translations")
        }
        
        let newETag = httpResponse.value(forHTTPHeaderField: "ETag")
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let apiResponse = try decoder.decode(ApiLocalizationsResponse.self, from: data)
            
            let count = apiResponse.availableLanguages?.count ?? 0
            print("LocalflowApi: Successfully decoded \(count) available languages from JSON")
            
            let defaultLangCode = (apiResponse.availableLanguages ?? []).first(where: { $0.isDefault })?.code ?? "en"
            
            let metadata = SyncMetadata(
                version: apiResponse.version,
                checksum: apiResponse.checksum,
                defaultLanguage: defaultLangCode,
                availableLanguages: (apiResponse.availableLanguages ?? []).map { LanguageInfo(code: $0.code, name: $0.name) },
                timestamp: apiResponse.publishedAt
            )
            let payload = TranslationsPayload(metadata: metadata, translations: apiResponse.localizations)
            
            print("LocalflowApi: Returning payload for version \\(metadata.version)")
            return (payload, newETag)
        } catch {
            print("LocalflowApi: Decoding failed! Error: \\(error)")
            if let jsonString = String(data: data, encoding: .utf8) {
                print("LocalflowApi: Raw JSON payload was: \\(jsonString)")
            }
            throw LocalflowError.decodingError(error)
        }
    }
}

private struct ApiLocalizationsResponse: Codable {
    let version: Int
    let publishedAt: Date
    let checksum: String
    let availableLanguages: [ApiLanguage]?
    let localizations: [String: [String: String]]
}

private struct ApiLanguage: Codable {
    let code: String
    let name: String
    let isDefault: Bool
}
