import SwiftUI

// MARK: - Drill Shell View
//
// REASON: Trước đây cùng một cấu trúc UI (top bar, progress bar,
// feedback view, CTA button) được copy trong cả WritingDrillView và
// ListeningDrillView (~150 dòng trùng lặp).
// Giờ tập trung tại đây để tuân thủ DRY principle.

/// Shell chung cho các drill module (Writing, Listening).
/// Chứa: top bar, progress bar, feedback, CTA button.
/// Content của từng station được truyền qua `stationContent` closure.
struct DrillShellView<StationContent: View>: View {

    // MARK: - Station Info Protocol

    let stationRawValue: Int
    let stationColorHex: String
    let stationTitle: String

    // MARK: - Feedback State

    let feedbackMessage: String
    let feedbackIsCorrect: Bool
    let showFeedback: Bool

    // MARK: - CTA State

    let ctaButtonText: String
    let ctaIsDisabled: Bool
    let onCTATapped: () -> Void

    // MARK: - Navigation

    let onQuit: () -> Void
    @Binding var showQuitAlert: Bool

    // MARK: - Confetti

    let showConfetti: Bool

    // MARK: - Content

    @ViewBuilder let stationContent: () -> StationContent

    // MARK: - Body

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                progressBar
                stationContent()
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                if showFeedback {
                    feedbackView
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .opacity
                        ))
                }

                ctaButton
            }

            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .alert("Quit Drill?", isPresented: $showQuitAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Quit", role: .destructive) { onQuit() }
        } message: {
            Text("Your progress will be lost. Are you sure?")
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button(action: { showQuitAlert = true }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(Color.App.surface)
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
            }

            Spacer()

            Text(stationTitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Spacer()

            Circle()
                .fill(Color(hex: stationColorHex))
                .frame(width: 36, height: 36)
                .overlay(
                    Text("\(stationRawValue)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        HStack(spacing: 6) {
            ForEach(1...4, id: \.self) { index in
                Rectangle()
                    .fill(
                        index <= stationRawValue
                        ? Color(hex: colorHexFor(station: index))
                        : Color.App.textSecondary.opacity(0.2)
                    )
                    .frame(height: 4)
                    .cornerRadius(2)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    // MARK: - Feedback View

    private var feedbackView: some View {
        HStack(spacing: 12) {
            Image(systemName: feedbackIsCorrect ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 18))
                .foregroundColor(feedbackIsCorrect ? Color.App.accentGreen : Color.App.accentRed)

            Text(feedbackMessage)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(feedbackIsCorrect ? Color.App.accentGreen : Color.App.accentRed)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            (feedbackIsCorrect ? Color.App.accentGreen : Color.App.accentRed)
                .opacity(0.08)
        )
        .cornerRadius(12)
        .padding(.horizontal, 20)
    }

    // MARK: - CTA Button

    private var ctaButton: some View {
        VStack(spacing: 0) {
            Divider()

            Button(action: onCTATapped) {
                Text(ctaButtonText)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        ctaIsDisabled
                        ? Color.App.textSecondary.opacity(0.3)
                        : Color(hex: stationColorHex)
                    )
                    .cornerRadius(16)
            }
            .disabled(ctaIsDisabled)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 8)
        }
        .background(Color.App.surface)
    }

    // MARK: - Helpers

    /// Trả về màu hex cho station 1-4.
    /// Override trong subclass hoặc truyền từ ngoài nếu màu khác.
    func colorHexFor(station: Int) -> String {
        let defaults: [String] = [
            "#007AFF", "#34C759", "#FF9500", "#AF52DE"
        ]
        guard station >= 1 && station <= 4 else { return "#ccc" }
        return defaults[station - 1]
    }
}
