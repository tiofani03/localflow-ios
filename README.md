# Locaflow iOS SDK

The **Locaflow iOS SDK** is a lightweight, efficient, and reactive localization solution designed to synchronize translations dynamically from the Locaflow platform to your iOS and macOS applications. Built from the ground up for modern Swift concurrency.

## Features
- **Over-the-Air (OTA) Updates**: Sync translation strings seamlessly without submitting a new app update.
- **Offline First**: Uses `NSCache` and persistent disk caching to ensure translations are always available, even when offline.
- **Reactive UI**: First-class support for `SwiftUI` using Combine and `ObservableObject`, as well as `UIKit` integration.
- **Thread Safe**: Built using Swift `actor` and `Sendable` types for robust multi-threading and background syncing.

## Documentation

For full integration guides, configuration options, and API references, please visit our official documentation:
[Locaflow iOS Documentation](http://localhost:3000/docs/ios-sdk/quickstart)

## Installation

The SDK is available via **Swift Package Manager (SPM)**.

Add the following dependency to your `Package.swift` or directly via Xcode:
```swift
dependencies: [
    .package(url: "https://github.com/locaflow/localflow-ios.git", from: "1.0.0")
]
```

## Quick Start

Initialize the SDK in your `App` struct or `AppDelegate`:

```swift
import Localflow

let config = try! LocalflowConfig(
    apiKey: "YOUR_API_KEY",
    baseUrl: "https://api.locaflow.com"
)
Localflow.shared.initialize(config: config)
```

Read strings directly:
```swift
let greeting = Localflow.shared.getString("home.greeting")
```

## License
MIT License
