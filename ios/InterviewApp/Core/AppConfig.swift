import Foundation

public enum AppConfig {
    public static let supabaseURL = URL(string: "https://your-project.supabase.co")!
    public static let supabaseAnonKey = "your-anon-key"
    
    // The web app's POST /api/interview/evaluate. nil means local estimates only.
    #if DEBUG
    public static let evaluationURL = URL(string: "http://localhost:3000/api/interview/evaluate")
    #else
    // shortcut: the web API has no public host yet, set its https URL here once it is deployed.
    public static let evaluationURL: URL? = nil
    #endif
    
    public static let appName = "11Interviews"
    public static let appVersion = "1.0.0"
}
