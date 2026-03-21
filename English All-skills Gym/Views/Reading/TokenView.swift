import SwiftUI

// MARK: - Token View

struct TokenView: View {
    let token: WordToken
    let isSelected: Bool
    let isCorrect: Bool?
    let onTap: () -> Void

    var body: some View {
        Text(token.text)
            .font(.body)
            .padding(.horizontal, isSelected ? 4 : 0)
            .padding(.vertical, isSelected ? 2 : 0)
            .background(background)
            .cornerRadius(4)
            .foregroundColor(foregroundColor)
            .onTapGesture {
                if !token.isWhitespace {
                    onTap()
                }
            }
    }

    private var background: Color {
        guard isSelected else { return .clear }
        if let correct = isCorrect {
            return correct ? Color.App.listening.opacity(0.3) : Color.App.grammar.opacity(0.3)
        }
        return Color.App.speaking.opacity(0.2)
    }

    private var foregroundColor: Color {
        guard isSelected, let correct = isCorrect else { return Color.App.textPrimary }
        return correct ? Color.App.listening : Color.App.grammar
    }
}
