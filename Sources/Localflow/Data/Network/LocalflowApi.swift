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
        self.session = URLSession(configuration: sessionConfig)
    }
    
    func fetchTranslations(eTag: String?) async throws -> (payload: TranslationsPayload?, newETag: String?) {
        let endpoint = config.baseUrl.appendingPathComponent("api/v1/translations")
        var request = URLRequest(url: endpoint)
        request.setValue("Bearer \(config.apiKey)", forHTTPHeaderField: "Authorization")
        
        if let eTag = eTag {
            request.setValue(eTag, forHTTPHeaderField: "If-None-Match")
        }
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw LocalflowError.networkError(NSError(domain: "Invalid Response", code: -1))
        }
        
        if httpResponse.statusCode == 304 {
            return (nil, eTag) // Not modified
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw LocalflowError.apiError(statusCode: httpResponse.statusCode, message: "Failed to fetch translations")
        }
        
        let newETag = httpResponse.value(forHTTPHeaderField: "ETag")
        
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let payload = try decoder.decode(TranslationsPayload.self, from: data)
            return (payload, newETag)
        } catch {
            throw LocalflowError.decodingError(error)
        }
    }
}
