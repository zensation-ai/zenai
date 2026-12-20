import Foundation

/// Environment configuration for the app
/// Allows configuring API URL without hardcoding IP addresses
/// Named AppEnvironment to avoid conflict with SwiftUI's @Environment
enum AppEnvironment {

    // MARK: - Production Configuration

    /// The Railway backend was shut down on 2026-10-02 and no production backend runs.
    /// Leave this nil until a new backend exists; real devices then use the Info.plist key
    /// APIBaseURL, the API_BASE_URL environment variable or the development IP.
    private static let productionURL: String? = nil

    // MARK: - API Configuration

    /// The base URL for the API backend
    /// Priority: Simulator→localhost, Real Device→Production URL, Fallback→Development IP
    static var apiBaseURL: String {
        #if targetEnvironment(simulator)
        // Simulator always uses localhost (backend running on Mac)
        return "http://localhost:3000"
        #else
        // Real device: Use production URL if configured
        if let prodURL = productionURL, !prodURL.isEmpty {
            return prodURL
        }

        // Check for custom API URL in Info.plist (for TestFlight/App Store)
        if let plistURL = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
           !plistURL.isEmpty {
            return plistURL
        }

        // Check environment variable
        if let customURL = ProcessInfo.processInfo.environment["API_BASE_URL"] {
            return customURL
        }

        // Fallback: Use development IP for local testing
        return "http://\(developmentIP):3000"
        #endif
    }

    /// Development IP address for real device testing (only used when no production URL)
    /// Configure via Info.plist key "DevelopmentIP" for local testing
    private static var developmentIP: String {
        // Try to read from Info.plist first
        if let ip = Bundle.main.object(forInfoDictionaryKey: "DevelopmentIP") as? String,
           !ip.isEmpty {
            return ip
        }
        // SECURITY: No hardcoded fallback IP - must be configured via Info.plist
        // This prevents accidental connection to wrong servers in production
        print("⚠️ Warning: No DevelopmentIP configured in Info.plist - falling back to localhost")
        return "localhost"
    }

    /// Check if using production backend
    static var isProduction: Bool {
        productionURL != nil && !isDebug
    }

    // MARK: - Environment Detection

    static var isDebug: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    static var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    // MARK: - Timeouts

    /// Default timeout for API requests in seconds
    static let defaultTimeout: TimeInterval = 30

    /// Extended timeout for voice memo processing
    static let voiceMemoTimeout: TimeInterval = 120

    /// Extended timeout for media uploads
    static let mediaUploadTimeout: TimeInterval = 180

    /// Structured timeouts for different operations
    enum Timeouts {
        static let standard: TimeInterval = 30
        static let aiProcessing: TimeInterval = 120
        static let upload: TimeInterval = 180
    }
}
