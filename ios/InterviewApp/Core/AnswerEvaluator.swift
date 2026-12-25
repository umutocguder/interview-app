import Foundation

public struct AnswerEvaluation: Codable, Equatable, Sendable {
    public let score: Int
    public let strengths: [String]
    public let improvements: [String]
    public let followUpQuestion: String
    public let provider: String
    
    public var isAI: Bool { provider == "gemini-flash" }
}

public enum AnswerEvaluator {
    /// The API rejects shorter answers.
    public static let minimumAnswerLength = 5
    
    /// Asks the web API for a score; falls back to a local estimate, whose `isAI` is false.
    public static func evaluate(
        content: LocalizedQuestionContent,
        answer: String,
        language: AppLanguage,
        endpoint: URL? = AppConfig.evaluationURL,
        session: URLSession = .shared
    ) async -> AnswerEvaluation {
        if let endpoint {
            do {
                return try await requestEvaluation(content: content, answer: answer, language: language, endpoint: endpoint, session: session)
            } catch {
                print("Evaluation API failed, using local estimate: \(error)")
            }
        }
        return localEstimate(content: content, answer: answer, language: language)
    }
    
    private static func requestEvaluation(
        content: LocalizedQuestionContent,
        answer: String,
        language: AppLanguage,
        endpoint: URL,
        session: URLSession
    ) async throws -> AnswerEvaluation {
        struct Body: Encodable {
            let questionTitle, questionText, idealAnswer: String
            let keyPoints: [String]
            let userAnswer, language: String
        }
        var request = URLRequest(url: endpoint, timeoutInterval: 30)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(Body(
            questionTitle: content.title,
            questionText: content.questionText,
            idealAnswer: content.idealAnswer,
            keyPoints: content.keyPoints,
            userAnswer: answer,
            language: language.rawValue
        ))
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(AnswerEvaluation.self, from: data)
    }
    
    static func localEstimate(content: LocalizedQuestionContent, answer: String, language: AppLanguage) -> AnswerEvaluation {
        let answerLower = answer.lowercased()
        let matched = content.keyPoints.filter { point in
            point.lowercased().split(separator: " ").contains { answerLower.contains($0) }
        }
        let isEn = language == .en
        return AnswerEvaluation(
            score: min(95, max(60, 50 + (matched.count * 12))),
            strengths: matched.isEmpty
                ? [isEn ? "Addressed the core interview question calmly." : "Soruya sakin ve anlaşılır bir üslupla yaklaşıldı."]
                : matched.map { isEn ? "Accurately touched upon '\($0)'." : "'\($0)' konusuna doğru temas edildi." },
            improvements: [
                isEn ? "Could illustrate performance trade-offs under heavy load." : "Yüksek yük altındaki performans ve bellek kısıtlarına daha çok değinilebilir."
            ],
            followUpQuestion: isEn
                ? "How would you write an automated unit test or profiling benchmark for this implementation?"
                : "Bu implementasyon için Instruments veya XCTest ile nasıl bir performans testi yazarsınız?",
            provider: "on-device"
        )
    }
}
