import SwiftUI
import SwiftData

struct GrammarDeckListView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = GrammarDeckViewModel()

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizationManager.shared.t("grammar.deck"))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.App.grammar)
                        Text(LocalizationManager.shared.t("grammar.title"))
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                    }
                    .padding(.top, 8)

                    if viewModel.decks.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "books.vertical")
                                .font(.system(size: 48))
                                .foregroundColor(Color.App.textSecondary.opacity(0.4))
                            Text(LocalizationManager.shared.t("grammar.noDecks"))
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(viewModel.decks) { deck in
                            NavigationLink(destination: GrammarTopicListView(
                                deck: deck, viewModel: viewModel
                            )) {
                                GrammarDeckCard(
                                    deck: deck,
                                    completedCount: viewModel.completedCount(in: deck)
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            ScreenLogger.log("GrammarDeckListView")
            viewModel.loadDecks(context: modelContext)
        }
    }
}

// MARK: - Deck Card

struct GrammarDeckCard: View {
    let deck: GrammarDeck
    let completedCount: Int

    var progress: Double {
        deck.totalTopics > 0 ? Double(completedCount) / Double(deck.totalTopics) : 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.App.grammar.opacity(0.12))
                        .frame(width: 52, height: 52)
                    Image(systemName: deck.iconName)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(Color.App.grammar)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(deck.title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color.App.textPrimary)
                    Text(deck.subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
                .padding(.leading, 4)

                Spacer()

                Text("\(completedCount)/\(deck.totalTopics)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color.App.grammar)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.App.background).frame(height: 5).cornerRadius(3)
                    Rectangle()
                        .fill(Color.App.grammar)
                        .frame(width: geo.size.width * progress, height: 5)
                        .cornerRadius(3)
                        .animation(.spring(response: 0.4), value: progress)
                }
            }
            .frame(height: 5)
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }
}
