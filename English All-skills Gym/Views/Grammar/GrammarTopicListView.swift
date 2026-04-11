import SwiftUI
import SwiftData

struct GrammarTopicListView: View {
    let deck: GrammarDeck
    @Bindable var viewModel: GrammarDeckViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()
            VStack(spacing: 0) {
                // Nav
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left").font(.system(size: 16, weight: .bold))
                            Text(LocalizationManager.shared.t("grammar.back")).font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundColor(Color.App.textPrimary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.vertical, 16)

                // Title
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizationManager.shared.t("grammar.deckBadge")).font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Color.App.grammar)
                        Text(deck.title).font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                        Text("\(viewModel.completedCount(in: deck))/\(deck.totalTopics) \(LocalizationManager.shared.t("grammar.topicsCompleted"))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.bottom, 20)

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(deck.topics.enumerated()), id: \.element.id) { index, topic in
                            let progress = viewModel.progress(for: topic)
                            NavigationLink(destination: GrammarWorkoutView(
                                topic: topic, deck: deck, modelContext: modelContext
                            ).onDisappear { viewModel.loadDecks() }) {
                                TopicRowCard(index: index + 1, topic: topic, progress: progress)
                            }
                        }
                    }
                    .padding(.horizontal, 20).padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            ScreenLogger.log("GrammarTopicListView", details: deck.title)
        }
    }
}

// MARK: - Topic Row Card

struct TopicRowCard: View {
    let index: Int
    let topic: GrammarTopic
    let progress: GrammarTopicProgress?

    var body: some View {
        HStack(spacing: 16) {
            // Index badge
            ZStack {
                Circle()
                    .fill(progress?.isCompleted == true ? Color.App.grammar : Color.App.background)
                    .frame(width: 40, height: 40)
                if progress?.isCompleted == true {
                    Image(systemName: "checkmark").font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(index)").font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title).font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                Text(topic.subtitle).font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                HStack(spacing: 4) {
                    Image(systemName: "clock").font(.system(size: 11))
                    Text("~\(topic.estimatedMinutes) \(LocalizationManager.shared.t("grammar.estimatedMinutes"))")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Color.App.textSecondary.opacity(0.7))
            }

            Spacer()

            if let p = progress {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(p.bestScore)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(p.isCompleted ? Color.App.grammar : Color.App.vocabulary)
                    Text(LocalizationManager.shared.t("grammar.points")).font(.system(size: 11)).foregroundColor(Color.App.textSecondary)
                }
            } else {
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color.App.neutralMid)
            }
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
    }
}

// MARK: - Workout Container (routes through the 4 steps)

struct GrammarWorkoutView: View {
    @State private var vm: GrammarTopicViewModel
    @Environment(\.dismiss) private var dismiss

    init(topic: GrammarTopic, deck: GrammarDeck, modelContext: ModelContext) {
        _vm = State(initialValue: GrammarTopicViewModel(
            topic: topic, deck: deck, modelContext: modelContext
        ))
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            Group {
                switch vm.currentStep {
                case .theory:
                    TheoryCarouselView(topic: vm.topic, onDone: { vm.completeTheory() })
                case .errorCorrection:
                    ErrorCorrectionView(viewModel: vm)
                case .sentenceBuilding:
                    SentenceBuildView(
                        exercises: vm.topic.exercises.sentenceBuildings,
                        onDone: { correct, total in vm.completeSentenceBuilding(correct: correct, total: total) }
                    )
                case .transformation:
                    TransformationView(viewModel: vm)
                case .result:
                    GrammarResultView(vm: vm)
                }
            }
            .transition(.asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            ))
        }
        .navigationBarHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .onAppear { ScreenLogger.log("GrammarWorkoutView", details: vm.topic.title) }
    }
}
