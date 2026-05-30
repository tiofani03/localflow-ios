import SwiftUI
import Localflow

struct ContentView: View {
    @EnvironmentObject private var i18n: LocalflowState
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                
                VStack(spacing: 10) {
                    LocalflowHtmlText("home.title")
                        .font(.largeTitle)
                        .padding(.top, 40)
                    
                    LocalflowHtmlText("home.subtitle", namedArgs: ["name": "Locaflow User", "app": "iOS SDK"])
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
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
                    
                    let _ = print("ContentView: Rendering with \\(i18n.availableLanguages.count) languages")
                    if !i18n.availableLanguages.isEmpty {
                        HStack {
                            Text("Switch:")
                            Spacer()
                            ForEach(i18n.availableLanguages, id: \.code) { lang in
                                Button(action: {
                                    Task { try? await Localflow.shared.setLanguage(lang.code) }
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
                    Task { 
                        print("ContentView: Force Sync Button Pressed!")
                        do {
                            try await Localflow.shared.forceSync()
                            print("ContentView: Force Sync Completed!")
                        } catch {
                            print("ContentView: Force Sync Failed with error: \\(error)")
                        }
                    }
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
            .navigationTitle(i18n.string("login_text_welcome_back"))
        }
    }
}

#Preview {
    LocalflowProvider {
        ContentView()
    }
}
