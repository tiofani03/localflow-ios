import SwiftUI
import Localflow

@main
struct SampleApp: App {
    
    init() {
        // Initialize Localflow SDK on app startup
        // Make sure you have a Localflow server running or use a real hosted API key
        do {
            let config = try LocalflowConfig(
                apiKey: "loc_live_6ae08dd90137d37c8c893598d8eb84cdff6b7deeef5864e192becc446b3e82cc",
                baseUrl: "https://localflow-1085648460092.asia-southeast2.run.app/",
                defaultLanguage: "id",
                syncIntervalMs: 60000,
                enableAutoSync: true,
                logLevel: .verbose,
                fallbackFileName: "localflow_fallback.json",
                fallbackBundle: .main
            )
            Localflow.shared.initialize(config: config)
        } catch {
            print("Failed to initialize Localflow: \\(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            LocalflowProvider {
                ContentView()
            }
        }
    }
}
