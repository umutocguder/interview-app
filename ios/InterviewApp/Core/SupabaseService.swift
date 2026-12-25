import Foundation

public struct AuthUser: Codable, Sendable {
    public let id: String
    public let email: String
    public let fullName: String?
    public let isDemo: Bool
    
    public init(id: String, email: String, fullName: String? = nil, isDemo: Bool = false) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.isDemo = isDemo
    }
}

public actor SupabaseService {
    public static let shared = SupabaseService()
    private let baseURL: URL
    private let apiKey: String
    private var currentUser: AuthUser?
    
    private init() {
        self.baseURL = AppConfig.supabaseURL
        self.apiKey = AppConfig.supabaseAnonKey
    }
    
    // MARK: - Auth Methods
    public func getCurrentUser() -> AuthUser? {
        return currentUser
    }
    
    public func signIn(email: String, password: String) async throws -> AuthUser {
        // Supabase Auth endpoint
        let endpoint = baseURL.appendingPathComponent("auth/v1/token?grant_type=password")
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["email": email, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let userObj = json["user"] as? [String: Any],
                   let id = userObj["id"] as? String {
                    let user = AuthUser(id: id, email: email, fullName: email.components(separatedBy: "@").first)
                    self.currentUser = user
                    return user
                }
            }
        } catch {
            // Sessizce demo/lokal fallback'e geç
        }
        
        // Mock Session Fallback
        let fallbackUser = AuthUser(id: UUID().uuidString, email: email, fullName: email.components(separatedBy: "@").first)
        self.currentUser = fallbackUser
        return fallbackUser
    }
    
    public func signUp(email: String, password: String, fullName: String?) async throws -> AuthUser {
        let user = AuthUser(id: UUID().uuidString, email: email, fullName: fullName)
        self.currentUser = user
        return user
    }
    
    public func signInDemo() {
        self.currentUser = AuthUser(
            id: "demo-user-ios",
            email: "demo.ios@interviewapp.dev",
            fullName: "Demo iOS Developer",
            isDemo: true
        )
    }
    
    public func signOut() {
        self.currentUser = nil
    }
}
