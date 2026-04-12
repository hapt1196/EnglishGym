import SwiftUI
import SwiftData

// MARK: - Speaking Practice View
//
// ✅ REFACTORED: Tách sub-views ra SpeakingStageViews.swift (Atomic Design).
// File này chỉ chứa shell chính và stage routing logic.

struct SpeakingPracticeView: View {
    let lesson: Lesson
    @State private var viewModel: SpeakingViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isPulsing = false
    @State private var hasAuthorization = false

    init(lesson: Lesson, modelContext: ModelContext) {
        self.lesson = lesson
        _viewModel = State(initialValue: SpeakingViewModel(lesson: lesson, modelContext: modelContext))
    }

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            VStack(spacing: 0) {
                navBar
                progressBar

                if viewModel.isFinished {
                    SpeakingCompleteView()
                } else if !hasAuthorization {
                    permissionDeniedView
                } else {
                    ScrollView {
                        VStack(spacing: 32) {
                            stageContent
                            liveTranscriptView
                            scoreIndicatorView
                        }
                        .padding(.horizontal, 24)
                    }
                    Spacer()
                    micButtonLayer
                }
            }
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear {
            ScreenLogger.log("SpeakingPracticeView", details: lesson.title)
            viewModel.speechManager.requestAuthorization { granted in
                hasAuthorization = granted
            }
        }
    }

    // MARK: - Nav Bar

    private var navBar: some View {
        VStack(spacing: 8) {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                }
                Spacer()
                Text("speaking.speakingDrill").localized()
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.speaking)
                    .tracking(1)
                Spacer()
                Image(systemName: "xmark").opacity(0)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(0..<4, id: \.self) { index in
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.App.neutralLight)
                            .cornerRadius(2)
                        if index < stageIndex() {
                            Rectangle()
                                .fill(Color.App.speaking)
                                .cornerRadius(2)
                        } else if index == stageIndex() {
                            Rectangle()
                                .fill(Color.App.speaking)
                                .frame(width: geo.size.width)
                                .cornerRadius(2)
                        }
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    // MARK: - Stage Content

    @ViewBuilder
    private var stageContent: some View {
        switch viewModel.currentStageType {
        case .word:
            WordStageView(viewModel: viewModel, lesson: lesson)
        case .chunk:
            ChunkStageView(viewModel: viewModel, lesson: lesson)
        case .sentence:
            SentenceStageView(viewModel: viewModel, lesson: lesson)
        case .monologue:
            MonologueStageView(viewModel: viewModel, lesson: lesson)
        }
    }

    // MARK: - Live Transcript

    @ViewBuilder
    private var liveTranscriptView: some View {
        if !viewModel.rawTranscript.isEmpty {
            Text(viewModel.rawTranscript)
                .font(.system(size: 16, design: .rounded))
                .foregroundColor(Color.App.textSecondary)
                .italic()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color.App.surface)
                .cornerRadius(12)
        }
    }

    // MARK: - Score Indicator

    @ViewBuilder
    private var scoreIndicatorView: some View {
        VStack(spacing: 12) {
            Text("speaking.accuracy").localized()
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)

            if viewModel.hasScored {
                Text("\(Int(viewModel.accuracyScore * 100))%")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(viewModel.hasPassedCurrentStage ? Color.App.listening : Color.App.grammar)

                if viewModel.hasPassedCurrentStage {
                    Button(action: { viewModel.moveToNextStage() }) {
                        Text("speaking.nextStage").localized()
                            .font(.system(size: 18, weight: .bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.App.speaking)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                    .padding(.top, 16)
                } else {
                    Text("speaking.retryMsg").localized()
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color.App.grammar)
                }
            } else {
                Text("--%")
                    .font(.system(size: 48, weight: .heavy))
                    .foregroundColor(Color.App.textSecondary.opacity(0.3))
                Text("speaking.ready").localized()
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }
        }
        .padding(.top, 24)
    }

    // MARK: - Mic Button Layer

    @ViewBuilder
    private var micButtonLayer: some View {
        if !viewModel.hasPassedCurrentStage {
            VStack(spacing: 16) {
                Text(viewModel.speechManager.isRecording ? "speaking.recording".localized() : "speaking.tapSpeak".localized())
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.textSecondary)
                    .opacity(isPulsing ? 0.8 : 1.0)
                    .animation(.easeInOut, value: isPulsing)

                ZStack {
                    if viewModel.speechManager.isRecording {
                        Circle()
                            .fill(Color.App.speaking.opacity(0.3))
                            .frame(width: 140, height: 140)
                            .scaleEffect(isPulsing ? 1.2 : 1.0)
                            .opacity(isPulsing ? 0 : 1)
                            .animation(Animation.easeInOut(duration: 1).repeatForever(autoreverses: false), value: isPulsing)
                    }

                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.speaking)
                                .frame(width: 80, height: 80)
                                .shadow(
                                    color: (viewModel.speechManager.isRecording ? Color.App.grammar : Color.App.speaking).opacity(0.4),
                                    radius: 10, x: 0, y: 5
                                )
                            Image(systemName: viewModel.speechManager.isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Permission Denied

    private var permissionDeniedView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 64))
                .foregroundColor(Color.App.textSecondary)
            Text("speaking.micDenied").localized()
                .font(.system(size: 20, weight: .bold))
            Text("speaking.micDeniedMsg").localized()
                .multilineTextAlignment(.center)
                .foregroundColor(Color.App.textSecondary)
                .padding(.horizontal, 32)
            Button("speaking.grantPermission").localized() {
                viewModel.speechManager.requestAuthorization { granted in
                    hasAuthorization = granted
                }
            }
            .padding()
            .background(Color.App.speaking)
            .foregroundColor(.white)
            .cornerRadius(12)
            Spacer()
        }
    }

    // MARK: - Actions

    private func toggleRecording() {
        if viewModel.speechManager.isRecording {
            viewModel.speechManager.stopRecording()
            viewModel.evaluateFinalScore()
            isPulsing = false
        } else {
            try? viewModel.speechManager.startRecording()
            isPulsing = true
        }
    }

    private func stageIndex() -> Int {
        switch viewModel.currentStageType {
        case .word:      return 0
        case .chunk:     return 1
        case .sentence:  return 2
        case .monologue: return 3
        }
    }
}
