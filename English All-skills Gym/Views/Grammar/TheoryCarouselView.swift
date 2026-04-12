import SwiftUI

struct TheoryCarouselView: View {
    let topic: GrammarTopic
    let onDone: () -> Void

    @State private var currentIndex: Int = 0
    @GestureState private var dragOffset: CGFloat = 0

    var cards: [TheoryCard] { topic.theoryCards }
    var isLastCard: Bool { currentIndex == cards.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            // Progress dots
            HStack(spacing: 6) {
                ForEach(0..<cards.count, id: \.self) { i in
                    Capsule()
                        .fill(i == currentIndex ? Color.App.grammar : Color.App.textSecondary.opacity(0.25))
                        .frame(width: i == currentIndex ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.3), value: currentIndex)
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 28)

            // Card
            ZStack {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    if index == currentIndex {
                        TheoryCardView(card: card)
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                            .id(card.id)
                    }
                }
            }
            .padding(.horizontal, 20)
            .gesture(
                DragGesture(minimumDistance: 30)
                    .onEnded { value in
                        if value.translation.width < -40 { goNext() }
                        else if value.translation.width > 40 { goPrev() }
                    }
            )

            Spacer()

            // CTA button
            if isLastCard {
                Button(action: onDone) {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text(LocalizationManager.shared.t("grammar.gotIt"))
                            .font(.system(size: 17, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.App.grammar)
                    .cornerRadius(16)
                    .shadow(color: Color.App.grammar.opacity(0.35), radius: 10, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Button(action: goNext) {
                    Text(LocalizationManager.shared.t("grammar.next"))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.App.grammar)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.App.grammar.opacity(0.1))
                        .cornerRadius(14)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .onAppear { ScreenLogger.log("TheoryCarouselView", details: topic.title) }
    }

    private func goNext() {
        guard currentIndex < cards.count - 1 else { return }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            currentIndex += 1
        }
    }

    private func goPrev() {
        guard currentIndex > 0 else { return }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            currentIndex -= 1
        }
    }
}

// MARK: - Theory Card View

struct TheoryCardView: View {
    let card: TheoryCard

    var cardIcon: String {
        switch card.cardType {
        case .formula: return "function"
        case .signal: return "flag.fill"
        case .example: return "text.quote"
        }
    }

    var cardColor: Color {
        switch card.cardType {
        case .formula: return Color.App.grammar
        case .signal: return Color.App.vocabulary
        case .example: return Color.App.accentBlue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Card type badge
            HStack(spacing: 8) {
                Image(systemName: cardIcon)
                    .font(.system(size: 13, weight: .bold))
                Text(card.title.uppercased())
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
            }
            .foregroundColor(cardColor)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(cardColor.opacity(0.1))
            .cornerRadius(8)

            // Body (highlight **text**)
            HighlightedText(text: card.body, highlights: card.formulaHighlights ?? [], highlightColor: cardColor)
                .font(.system(size: 18, weight: .medium))
                .lineSpacing(6)
                .foregroundColor(Color.App.textPrimary)

            // Play audio button if example
            if let sentence = card.exampleSentence {
                Button(action: {
                    TextToSpeechService.shared.speak(sentence, speed: .normal)
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.system(size: 16))
                        Text(sentence)
                            .font(.system(size: 15, weight: .medium))
                            .multilineTextAlignment(.leading)
                    }
                    .foregroundColor(cardColor)
                    .padding(14)
                    .background(cardColor.opacity(0.08))
                    .cornerRadius(12)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(Color.App.surface)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 6)
    }
}

// MARK: - Highlighted Text (parses **bold**)

struct HighlightedText: View {
    let text: String
    let highlights: [String]
    let highlightColor: Color

    var body: some View {
        // Parse **bold** markers and build attributed-style text
        let parts = parseMarkdown(text)
        return parts.reduce(Text("")) { acc, part in
            if part.isBold {
                return acc + Text(part.text).bold().foregroundColor(highlightColor)
            } else {
                return acc + Text(part.text)
            }
        }
    }

    struct TextPart { let text: String; let isBold: Bool }

    private func parseMarkdown(_ raw: String) -> [TextPart] {
        var parts: [TextPart] = []
        var remaining = raw
        while let open = remaining.range(of: "**") {
            let before = String(remaining[remaining.startIndex..<open.lowerBound])
            if !before.isEmpty { parts.append(TextPart(text: before, isBold: false)) }
            remaining = String(remaining[open.upperBound...])
            if let close = remaining.range(of: "**") {
                let bold = String(remaining[remaining.startIndex..<close.lowerBound])
                parts.append(TextPart(text: bold, isBold: true))
                remaining = String(remaining[close.upperBound...])
            }
        }
        if !remaining.isEmpty { parts.append(TextPart(text: remaining, isBold: false)) }
        return parts
    }
}
