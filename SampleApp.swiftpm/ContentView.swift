import SwiftUI
import Combine
import Localflow

// A basic observable wrapper around Localflow
class TranslationManager: ObservableObject {
    static let shared = TranslationManager()
    
    @Published var translations: [String: String] = [:]
    @Published var currentLanguage: String = "en"
    @Published var availableLanguages: [LanguageInfo] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        do {
            try Localflow.shared.observeTranslations()
                .receive(on: DispatchQueue.main)
                .assign(to: &$translations)
                
            try Localflow.shared.observeLanguage()
                .receive(on: DispatchQueue.main)
                .assign(to: &$currentLanguage)
                
            // Simulate fetching languages every time translations update
            try Localflow.shared.observeTranslations()
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in
                    self?.availableLanguages = (try? Localflow.shared.getAvailableLanguages()) ?? []
                }
                .store(in: &cancellables)
                
        } catch {
            print("TranslationManager init error: \\(error)")
        }
    }
    
    func t(_ key: String) -> String {
        return translations[key] ?? key
    }
    
    func switchLanguage(_ code: String) {
        Task {
            try? await Localflow.shared.setLanguage(code)
        }
    }
    
    func syncNow() {
        Task {
            try? await Localflow.shared.sync()
        }
    }
}

struct ContentView: View {
    @StateObject private var i18n = TranslationManager.shared
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                
                VStack(spacing: 10) {
                    Text(i18n.t("home.greeting"))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(i18n.t("home.subtitle"))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 40)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 15) {
                    Text("Settings")
                        .font(.headline)
                    
                    HStack {
                        Text("Active Language:")
                        Spacer()
                        Text(i18n.currentLanguage.uppercased())
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    if !i18n.availableLanguages.isEmpty {
                        HStack {
                            Text("Switch:")
                            Spacer()
                            ForEach(i18n.availableLanguages, id: \.code) { lang in
                                Button(action: {
                                    i18n.switchLanguage(lang.code)
                                }) {
                                    Text(lang.code.uppercased())
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(i18n.currentLanguage == lang.code ? Color.blue : Color.gray.opacity(0.2))
                                        .foregroundColor(i18n.currentLanguage == lang.code ? .white : .primary)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal)
                
                Spacer()
                
                Button(action: {
                    i18n.syncNow()
                }) {
                    HStack {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Force Sync")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle(i18n.t("app.title"))
        }
    }
}

#Preview {
    ContentView()
}
