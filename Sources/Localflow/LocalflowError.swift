import Foundation

public enum LocalflowError: Error, LocalizedError {
    case notInitialized
    case configurationError(String)
    case networkError(Error)
    case apiError(statusCode: Int, message: String)
    case decodingError(Error)
    case cacheError(String)
    
    public var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "Localflow SDK has not been initialized. Call Localflow.shared.initialize() first."
        case .configurationError(let message):
            return "Configuration Error: \(message)"
        case .networkError(let error):
            return "Network Error: \(error.localizedDescription)"
        case .apiError(let statusCode, let message):
            return "API Error (\(statusCode)): \(message)"
        case .decodingError(let error):
            return "Decoding Error: \(error.localizedDescription)"
        case .cacheError(let message):
            return "Cache Error: \(message)"
        }
    }
}
