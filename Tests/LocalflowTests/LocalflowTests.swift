import Testing
@testable import Localflow

@Test func testConfigFallbackAsset() throws {
    let config = try LocalflowConfig(
        apiKey: "loc_live_test",
        baseUrl: "https://example.com",
        fallbackFileName: "test_fallback.json"
    )
    #expect(config.fallbackFileName == "test_fallback.json")
}

@Test func testStringNamedArguments() async throws {
    let config = try LocalflowConfig(
        apiKey: "loc_live_test",
        baseUrl: "https://example.com"
    )
    Localflow.shared.initialize(config: config)
    
    // Test the formatting function on LocalflowState without needing to wait for sync
    let state = LocalflowState.shared
    
    let result = state.string("Hello {name}, welcome to {app}!", namedArgs: ["name": "Alice", "app": "Wonderland"])
    #expect(result == "Hello Alice, welcome to Wonderland!")
}
