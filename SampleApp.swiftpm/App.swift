import SwiftUI
import Localflow

@main
struct SampleApp: App {
    
    init() {
        // Initialize Localflow SDK on app startup
        // Make sure you have a Localflow server running or use a real hosted API key
        do {
            let config = try LocalflowConfig(
                apiKey: "loc_live_demo_key",
                baseUrl: "http://localhost:3000",
                defaultLanguage: "en",
                syncIntervalMs: 60000,
                enableAutoSync: true
            )
            Localflow.shared.initialize(config: config)
        } catch {
            print("Failed to initialize Localflow: \\(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
