import XCTest
@testable import InterviewApp

final class InterviewAppTests: XCTestCase {
    
    func testLanguageManagerToggle() async {
        let manager = await LanguageManager.shared
        await manager.setLanguage(.tr)
        var lang = await manager.currentLanguage
        XCTAssertEqual(lang, .tr)
        
        await manager.toggleLanguage()
        lang = await manager.currentLanguage
        XCTAssertEqual(lang, .en)
        
        let appName = await manager.appName
        XCTAssertEqual(appName, "11Interviews")
        
        let starredLabel = await manager.starredFilter
        XCTAssertEqual(starredLabel, "Starred")
        
        await manager.setLanguage(.tr)
        let starredTr = await manager.starredFilter
        XCTAssertEqual(starredTr, "Yıldızlılar")
    }
    
    func testQuestionBilingualContentCompleteness() {
        let questions = QuestionRepository.shared.questions
        XCTAssertFalse(questions.isEmpty, "Questions repository should not be empty")
        
        for q in questions {
            let tr = q.content(for: .tr)
            XCTAssertFalse(tr.title.isEmpty, "TR title should not be empty for \(q.id)")
            XCTAssertFalse(tr.questionText.isEmpty, "TR questionText should not be empty for \(q.id)")
            XCTAssertFalse(tr.idealAnswer.isEmpty, "TR idealAnswer should not be empty for \(q.id)")
            XCTAssertFalse(tr.keyPoints.isEmpty, "TR keyPoints should not be empty for \(q.id)")
            
            let en = q.content(for: .en)
            XCTAssertFalse(en.title.isEmpty, "EN title should not be empty for \(q.id)")
            XCTAssertFalse(en.questionText.isEmpty, "EN questionText should not be empty for \(q.id)")
            XCTAssertFalse(en.idealAnswer.isEmpty, "EN idealAnswer should not be empty for \(q.id)")
            XCTAssertFalse(en.keyPoints.isEmpty, "EN keyPoints should not be empty for \(q.id)")
            
            XCTAssertNotEqual(tr.title, en.title, "TR and EN titles must be distinct translations for \(q.id)")
        }
    }
    
    func testDashboardFiltering() async {
        let vm = await DashboardViewModel()
        
        // Filter senior only
        await MainActor.run {
            vm.difficultyFilter = "senior"
            let seniorList = vm.filteredQuestions(for: .tr)
            XCTAssertTrue(seniorList.allSatisfy { $0.difficulty == .senior })
            
            // Search filter in English
            vm.difficultyFilter = "all"
            vm.searchQuery = "actor"
            let searchResults = vm.filteredQuestions(for: .en)
            XCTAssertFalse(searchResults.isEmpty)
        }
    }
    
    private func evaluateWithStub(status: Int, body: String) async -> AnswerEvaluation {
        StubProtocol.status = status
        StubProtocol.body = Data(body.utf8)
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubProtocol.self]
        return await AnswerEvaluator.evaluate(
            content: QuestionRepository.shared.questions[0].tr,
            answer: "property tracking",
            language: .tr,
            endpoint: URL(string: "https://example.test/evaluate"),
            session: URLSession(configuration: config)
        )
    }
    
    func testEvaluationUsesServerScore() async {
        let result = await evaluateWithStub(status: 200, body: """
        {"score":37,"strengths":["a"],"improvements":["b"],"suggestedAnswer":"c","followUpQuestion":"d","provider":"gemini-flash","rateLimitInfo":{"remaining":2}}
        """)
        XCTAssertEqual(result.score, 37)
        XCTAssertTrue(result.isAI)
    }
    
    func testEvaluationFallbackIsNotLabelledAsAI() async {
        let failed = await evaluateWithStub(status: 500, body: "{}")
        XCTAssertFalse(failed.isAI)
        let serverLocal = await evaluateWithStub(status: 200, body: """
        {"score":45,"strengths":[],"improvements":[],"followUpQuestion":"d","provider":"smart-local-ai"}
        """)
        XCTAssertEqual(serverLocal.score, 45)
        XCTAssertFalse(serverLocal.isAI)
    }
}

private final class StubProtocol: URLProtocol {
    nonisolated(unsafe) static var status = 200
    nonisolated(unsafe) static var body = Data()
    
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Self.body)
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}
