# Locaflow iOS SDK

The **Locaflow iOS SDK** is a lightweight, efficient, and reactive localization solution designed to synchronize translations dynamically from the Locaflow platform to your iOS and macOS applications. Built from the ground up for modern Swift concurrency.

## Features
- **Over-the-Air (OTA) Updates**: Sync translation strings seamlessly without submitting a new app update.
- **Offline First**: Uses `NSCache` and persistent disk caching to ensure translations are always available, even when offline.
- **Reactive UI**: First-class support for `SwiftUI` using Combine and `ObservableObject`, as well as `UIKit` integration.
- **Thread Safe**: Built using Swift `actor` and `Sendable` types for robust multi-threading and background syncing.

## Documentation

For full integration guides, configuration options, and API references, please visit our official documentation:
[Locaflow iOS Documentation](https://localflow-1085648460092.asia-southeast2.run.app/docs/mobile-sdk/ios-sdk/quickstart)

## Installation

The SDK is available via **Swift Package Manager (SPM)**.

Add the following dependency to your `Package.swift` or directly via Xcode:
```swift
dependencies: [
    .package(url: "https://github.com/tiofani03/localflow-ios.git", from: "1.0.0")
]
```

## Quick Start

Initialize the SDK in your `App` struct or `AppDelegate`:

```swift
import Localflow

let config = try! LocalflowConfig(
    apiKey: "YOUR_API_KEY",
    baseUrl: "https://localflow-1085648460092.asia-southeast2.run.app",
    fallbackFileName: "localflow_fallback.json" // Load from Bundle before network sync
)
Localflow.shared.initialize(config: config)
```

### SwiftUI Integration

For SwiftUI, wrap your root view in `LocalflowProvider` and use our native text helpers for automatic updates and HTML rendering:

```swift
import SwiftUI
import Localflow

@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            LocalflowProvider {
                ContentView()
            }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var i18n: LocalflowState

    var body: some View {
        VStack {
            // Render basic HTML tags like <b> and <i> using native OS components
            LocalflowHtmlText("home.title")
            
            // Format strings with named placeholders e.g., "Hello {name}"
            LocalflowHtmlText("home.subtitle", namedArgs: ["name": "Alice"])
            
            // Or get the raw string directly
            Text(i18n.string("login.button"))
        }
    }
}
```

## License
MIT License
