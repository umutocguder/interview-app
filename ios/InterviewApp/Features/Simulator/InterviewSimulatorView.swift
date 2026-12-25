import SwiftUI
import AVFoundation

public struct InterviewSimulatorView: View {
    public let questions: [Question]
    public let language: AppLanguage
    
    @Environment(\.dismiss) private var dismiss
    @State private var timeRemaining = 180 // 3 minutes
    @State private var timerActive = true
    @State private var currentQuestionIndex = 0
    @State private var userNotes = ""
    @State private var isEvaluating = false
    @State private var isSpeaking = false
    @State private var evaluation: AnswerEvaluation?
    
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    public init(questions: [Question], language: AppLanguage = .tr) {
        self.questions = questions.isEmpty ? QuestionRepository.shared.questions : questions
        self.language = language
    }
    
    public var body: some View {
        NavigationStack {
            let currentQ = questions[currentQuestionIndex]
            let content = currentQ.content(for: language)
            let lm = LanguageManager.shared
            
            ScrollView {
                VStack(spacing: 20) {
                    // Timer Bar
                    HStack {
                        Label("\(timeRemaining / 60):\(String(format: "%02d", timeRemaining % 60))", systemImage: "clock.fill")
                            .font(.headline.monospacedDigit())
                            .foregroundStyle(timeRemaining < 30 ? .red : .primary)
                        
                        Spacer()
                        
                        Text("\(currentQuestionIndex + 1)/\(questions.count)")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.1))
                            .foregroundStyle(.blue)
                            .clipShape(Capsule())
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // Interviewer Question Card
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(lm.interviewerQuestion)
                                .font(.caption.bold())
                                .foregroundStyle(.blue)
                            
                            Spacer()
                            
                            Button {
                                toggleSpeech(text: "\(content.title). \(content.questionText)")
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: isSpeaking ? "speaker.slash.fill" : "speaker.wave.2.fill")
                                    Text(isSpeaking ? "Stop" : "Listen")
                                }
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.1))
                                .clipShape(Capsule())
                            }
                        }
                        
                        Text(content.title)
                            .font(.headline)
                        
                        Text(content.questionText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color.blue.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // User Answer Area
                    VStack(alignment: .leading, spacing: 8) {
                        Text(lm.yourAnswer)
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        
                        TextEditor(text: $userNotes)
                            .frame(minHeight: 120)
                            .padding(8)
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.secondary.opacity(0.2)))
                    }
                    
                    // AI Evaluation Button or Results
                    if let evaluation {
                        // AI Evaluation Result Panel
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Image(systemName: "award.fill")
                                    .font(.title2)
                                    .foregroundStyle(.orange)
                                
                                VStack(alignment: .leading) {
                                    Text(lm.scoreTitle)
                                        .font(.caption.bold())
                                        .foregroundStyle(.secondary)
                                    Text("\(evaluation.score) / 100")
                                        .font(.title3.bold())
                                }
                                
                                Spacer()
                                
                                Text(lm.evaluationSource(isAI: evaluation.isAI))
                                    .font(.caption2.monospaced())
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                            
                            Divider()
                            
                            // Strengths
                            VStack(alignment: .leading, spacing: 6) {
                                Label(lm.strengthsTitle, systemImage: "checkmark.circle.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.green)
                                
                                ForEach(evaluation.strengths, id: \.self) { str in
                                    Text("• \(str)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            // Improvements
                            VStack(alignment: .leading, spacing: 6) {
                                Label(lm.improvementsTitle, systemImage: "exclamationmark.triangle.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.orange)
                                
                                ForEach(evaluation.improvements, id: \.self) { imp in
                                    Text("• \(imp)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            // Follow-up question
                            VStack(alignment: .leading, spacing: 4) {
                                Label(lm.followUpTitle, systemImage: "questionmark.circle.fill")
                                    .font(.caption.bold())
                                    .foregroundStyle(.purple)
                                Text("\"\(evaluation.followUpQuestion)\"")
                                    .font(.caption.italic())
                                    .foregroundStyle(.primary)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.purple.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            // Next question button
                            Button {
                                nextQuestion()
                            } label: {
                                HStack {
                                    Text(currentQuestionIndex < questions.count - 1 ? lm.nextQuestion : lm.completeInterview)
                                    Image(systemName: "arrow.right")
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .padding(.top, 4)
                        }
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    } else {
                        Button {
                            evaluateAnswer(content: content)
                        } label: {
                            HStack {
                                if isEvaluating {
                                    ProgressView().tint(.white)
                                    Text(lm.evaluatingAI)
                                } else {
                                    Image(systemName: "sparkles")
                                    Text(lm.evaluateWithAI)
                                }
                            }
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isAnswerTooShort ? Color.gray : Color.blue)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(isAnswerTooShort || isEvaluating)
                    }
                }
                .padding()
            }
            .navigationTitle("Simulator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        stopSpeech()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func toggleSpeech(text: String) {
        if speechSynthesizer.isSpeaking {
            stopSpeech()
        } else {
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: language.bcp47)
            utterance.rate = 0.5
            speechSynthesizer.speak(utterance)
            isSpeaking = true
        }
    }
    
    private func stopSpeech() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        isSpeaking = false
    }
    
    private var isAnswerTooShort: Bool {
        userNotes.trimmingCharacters(in: .whitespacesAndNewlines).count < AnswerEvaluator.minimumAnswerLength
    }
    
    private func evaluateAnswer(content: LocalizedQuestionContent) {
        isEvaluating = true
        stopSpeech()
        
        Task {
            evaluation = await AnswerEvaluator.evaluate(content: content, answer: userNotes, language: language)
            isEvaluating = false
        }
    }
    
    private func nextQuestion() {
        stopSpeech()
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            userNotes = ""
            timeRemaining = 180
            evaluation = nil
        } else {
            dismiss()
        }
    }
}
