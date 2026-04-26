import SwiftUI

// MARK: - Word Bank Station View (Station 1)

/// Station 1: Sentence Reordering using Word Bank approach.
/// Users tap words to arrange them in the correct order.
struct WordBankStationView: View {
    @Bindable var viewModel: WritingDrillViewModel
    let exercise: TranslationExercise

    @State private var showError = false
    @State private var shakeOffset: CGFloat = 0

    @Namespace private var tokenNamespace

    private var shakeDuration: Double { 0.08 }

    private func performShakeAnimation() {
        withAnimation(.linear(duration: shakeDuration).repeatCount(3, autoreverses: true)) {
            shakeOffset = 10
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.linear(duration: shakeDuration)) {
                shakeOffset = 0
            }
        }
    }

    private var targetBorderColor: Color {
        if viewModel.feedbackState.isCorrect {
            return Color.App.accentGreen
        } else if showError {
            return Color.App.accentRed
        }
        return Color.App.textSecondary.opacity(0.3)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    promptCard
                    targetArea
                    wordBank
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            viewModel.initializeWordBank()
            ScreenLogger.log("WordBankStationView")
        }
        .onChange(of: viewModel.feedbackState) { _, newValue in
            if newValue.isError {
                showError = true
                WritingHaptic.error()
                performShakeAnimation()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showError = false
                }
            }
        }
    }

    private var promptCard: some View {
        VStack(spacing: 16) {
            Text(exercise.promptVietnamese)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(6)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }

    private var targetArea: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "text.cursor")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.writing)

                Text("writing.yourAnswer".localized())
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)

                Spacer()

                Text("\(viewModel.selectedTokenOrder.count)/\(viewModel.wordBankTokens.count)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.App.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                targetBorderColor,
                                lineWidth: viewModel.feedbackState.isCorrect || showError ? 2 : 1.5
                            )
                    )

                if viewModel.selectedTokenOrder.isEmpty {
                    Text("writing.tapToSelect".localized())
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color.App.textSecondary.opacity(0.5))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.vertical, 40)
                } else {
                    FlowLayout(spacing: 8) {
                        ForEach(viewModel.selectedTokenOrder, id: \.self) { tokenId in
                            if let token = viewModel.wordBankTokens.first(where: { $0.id == tokenId }) {
                                TokenChip(
                                    token: token,
                                    namespace: tokenNamespace,
                                    isInTarget: true,
                                    onTap: { viewModel.removeTokenFromWordBank(tokenId) }
                                )
                            }
                        }
                    }
                    .padding(16)
                    .offset(x: shakeOffset)
                }
            }
            .frame(minHeight: 100)
        }
    }

    private var wordBank: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "textformat.abc")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.writing)

                Text("writing.wordBank".localized())
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
            }

            FlowLayout(spacing: 8) {
                ForEach(viewModel.wordBankTokens) { token in
                    let isSelected = viewModel.selectedTokenOrder.contains(token.id)

                    TokenChip(
                        token: token,
                        namespace: tokenNamespace,
                        isInTarget: false,
                        isSelected: isSelected,
                        onTap: {
                            if !isSelected {
                                viewModel.addTokenToWordBank(token.id)
                            }
                        }
                    )
                    .opacity(isSelected ? 0.3 : 1.0)
                    .allowsHitTesting(!isSelected)
                }
            }
            .padding(16)
            .background(Color.App.background)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [8, 4]))
                    .foregroundColor(Color.App.textSecondary.opacity(0.3))
            )
        }
    }
}

// MARK: - Token Chip

private struct TokenChip: View {
    let token: WritingWordToken
    let namespace: Namespace.ID
    let isInTarget: Bool
    var isSelected: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            Text(token.text)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(isInTarget ? .white : Color.App.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    isInTarget
                        ? Color(hex: WritingStationType.translation.colorHex)
                        : Color.App.surface
                )
                .cornerRadius(10)
                .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeFlow(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeFlow(in: bounds.width, subviews: subviews)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                      y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    private func computeFlow(in maxWidth: CGFloat, subviews: Subviews) -> FlowResult {
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var positions: [CGPoint] = []

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return FlowResult(size: CGSize(width: maxWidth, height: y + rowHeight), positions: positions)
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []
    }
}
