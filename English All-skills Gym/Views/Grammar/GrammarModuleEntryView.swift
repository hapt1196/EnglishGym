import SwiftUI
import SwiftData

// MARK: - Grammar Module Entry View

/// Entry point cho Grammar module — Quick Start 1-tap + expandable deck cards.
/// Pattern identical to WritingModuleEntryView.
struct GrammarModuleEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var decks: [GrammarDeck] = []
    @State private var isLoading = true
    @State private var expandedDeckID: String?
    @State private var selectedTopic: GrammarTopic?

    private let dataLoader = GrammarDataLoader.shared

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if isLoading {
                ProgressView().scaleEffect(1.2)
            } else if decks.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .navigationTitle("grammar.title".localized())
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(item: $selectedTopic) { topic in
            if let deck = deck(for: topic) {
                GrammarWorkoutView(
                    topic: topic,
                    deck: deck,
                    modelContext: modelContext
                )
            }
        }
        .onAppear {
            ScreenLogger.log("GrammarModuleEntryView")
            loadDecks()
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                quickStartButton

                ForEach(decks) { deck in
                    GrammarDeckExpandableCard(
                        deck: deck,
                        isExpanded: expandedDeckID == deck.id,
                        onToggle: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                expandedDeckID = (expandedDeckID == deck.id) ? nil : deck.id
                            }
                        },
                        onSelectTopic: { topic in
                            selectedTopic = topic
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Quick Start Button

    private var quickStartButton: some View {
        Button(action: startQuickExercise) {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                    .font(.system(size: 14, weight: .bold))
                Text("grammar.quickStart".localized())
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.App.grammar)
            .cornerRadius(16)
            .shadow(color: Color.App.grammar.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "puzzlepiece.fill")
                .font(.system(size: 48))
                .foregroundColor(Color.App.grammar.opacity(0.4))

            Text("grammar.empty".localized())
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)
        }
    }

    // MARK: - Data

    private func loadDecks() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = dataLoader.loadAllDecks()
            DispatchQueue.main.async {
                self.decks = loaded
                self.isLoading = false
            }
        }
    }

    private func startQuickExercise() {
        guard let firstDeck = decks.first,
              let firstTopic = firstDeck.topics.first else { return }
        selectedTopic = firstTopic
    }

    private func deck(for topic: GrammarTopic) -> GrammarDeck? {
        decks.first { $0.topics.contains { $0.id == topic.id } }
    }
}

// MARK: - Expandable Deck Card

private struct GrammarDeckExpandableCard: View {
    let deck: GrammarDeck
    let isExpanded: Bool
    let onToggle: () -> Void
    let onSelectTopic: (GrammarTopic) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onToggle) {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.App.grammar.opacity(0.12))
                            .frame(width: 56, height: 56)

                        Image(systemName: deck.iconName)
                            .font(.system(size: 24))
                            .foregroundColor(Color.App.grammar)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(deck.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)

                        Text(deck.subtitle)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                            .lineLimit(2)

                        HStack(spacing: 16) {
                            Label {
                                Text("\(deck.topics.count) ").fontWeight(.medium) + Text("topics")
                            } icon: { Image(systemName: "list.bullet") }
                        }
                        .font(.system(size: 12))
                        .foregroundColor(Color.App.textSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)
                }
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(20, corners: isExpanded ? [.topLeft, .topRight] : .allCorners)
            }
            .buttonStyle(PlainButtonStyle())

            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(Array(deck.topics.enumerated()), id: \.element.id) { index, topic in
                        GrammarTopicRowView(
                            index: index + 1,
                            topic: topic,
                            isLast: index == deck.topics.count - 1,
                            onTap: { onSelectTopic(topic) }
                        )
                    }
                }
                .background(Color.App.surface.opacity(0.5))
                .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Topic Row

private struct GrammarTopicRowView: View {
    let index: Int
    let topic: GrammarTopic
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.App.grammar.opacity(0.12))
                        .frame(width: 36, height: 36)
                    Text("\(index)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color.App.grammar)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(topic.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(topic.subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Image(systemName: "clock").font(.system(size: 11))
                        Text("~\(topic.estimatedMinutes) min")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color.App.textSecondary.opacity(0.7))
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color.App.grammar)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())

        if !isLast {
            Divider()
                .padding(.leading, 72)
                .padding(.horizontal, 20)
        }
    }
}

