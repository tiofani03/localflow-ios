import SwiftUI
import Combine

/// A state object that tracks the current language and translations from Localflow.
public class LocalflowState: ObservableObject, @unchecked Sendable {
    public static let shared = LocalflowState()
    
    @Published public private(set) var translations: [String: String] = [:]
    @Published public private(set) var currentLanguage: String = "en"
    @Published public private(set) var availableLanguages: [LanguageInfo] = []
    
    private var isObserving = false
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    public func setupObservers() {
        guard Localflow.shared.isInitialized, !isObserving else { return }
        
        do {
            try Localflow.shared.observeTranslations()
                .receive(on: DispatchQueue.main)
                .sink { [weak self] in self?.translations = $0 }
                .store(in: &cancellables)
                
            try Localflow.shared.observeLanguage()
                .receive(on: DispatchQueue.main)
                .sink { [weak self] in self?.currentLanguage = $0 }
                .store(in: &cancellables)
                
            try Localflow.shared.observeAvailableLanguages()
                .receive(on: DispatchQueue.main)
                .sink { [weak self] langs in 
                    print("LocalflowState: Received \\(langs.count) available languages from SyncManager")
                    self?.availableLanguages = langs 
                }
                .store(in: &cancellables)
                
            isObserving = true
        } catch {
            print("LocalflowState: Error setting up observers - \(error)")
        }
    }
    
    /// Get localized string for a key.
    public func string(_ key: String, namedArgs: [String: Any] = [:]) -> String {
        var raw = translations[key] ?? key
        if !namedArgs.isEmpty {
            for (k, v) in namedArgs {
                raw = raw.replacingOccurrences(of: "{\(k)}", with: "\(v)")
            }
        }
        return raw
    }
}

/// A wrapper view that injects LocalflowState into the environment and ensures observers are set up.
public struct LocalflowProvider<Content: View>: View {
    @ObservedObject private var state = LocalflowState.shared
    private let content: Content
    
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
        state.setupObservers()
    }
    
    public var body: some View {
        content
            .environmentObject(state)
    }
}
