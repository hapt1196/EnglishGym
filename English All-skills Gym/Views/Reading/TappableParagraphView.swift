import SwiftUI

// MARK: - Tappable Paragraph View

struct TappableParagraphView: View {
    let paragraphBody: String
    let correctAnswer: String
    @Binding var selectedRange: Range<String.Index>?
    @Binding var isAnswerRevealed: Bool

    private var tokens: [WordToken] {
        paragraphBody.tokenized()
    }

    var body: some View {
        ReadingFlowLayout(spacing: 2) {
            ForEach(tokens) { token in
                TokenView(
                    token: token,
                    isSelected: isTokenSelected(token),
                    isCorrect: isAnswerRevealed ? isSelectionCorrect() : nil
                ) {
                    handleTap(on: token)
                }
            }
        }
        .onLongPressGesture {
            showDictionary()
        }
    }

    private func isTokenSelected(_ token: WordToken) -> Bool {
        guard let sel = selectedRange else { return false }
        return token.rangeInOriginal.overlaps(sel)
    }

    private func isSelectionCorrect() -> Bool {
        guard let range = selectedRange else { return false }
        let selected = String(paragraphBody[range])
        let trimmed = selected.trimmingCharacters(in: .whitespacesAndNewlines)

        // Also check if selected contains the correct answer
        return trimmed == correctAnswer || trimmed.contains(correctAnswer)
    }

    private func handleTap(on token: WordToken) {
        guard !isAnswerRevealed else { return }

        // Expand selection: if tap adjacent to existing selection, expand
        if let existing = selectedRange {
            if token.rangeInOriginal.lowerBound == existing.upperBound {
                selectedRange = existing.lowerBound..<token.rangeInOriginal.upperBound
            } else if token.rangeInOriginal.upperBound == existing.lowerBound {
                selectedRange = token.rangeInOriginal.lowerBound..<existing.upperBound
            } else {
                selectedRange = token.rangeInOriginal
            }
        } else {
            selectedRange = token.rangeInOriginal
        }
    }

    private func showDictionary() {
        guard let range = selectedRange else { return }
        let word = String(paragraphBody[range])
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm: word) else { return }
        let vc = UIReferenceLibraryViewController(term: word)

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(vc, animated: true)
        }
    }
}
