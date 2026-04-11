import SwiftUI
import SwiftData

struct GrammarResultView: View {
    @Bindable var vm: GrammarTopicViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Trophy / Icon
            ZStack {
                Circle()
                    .fill(Color.App.accentGreen.opacity(0.12))
                    .frame(width: 120, height: 120)
                Image(systemName: vm.totalScore >= 70 ? "trophy.fill" : "arrow.clockwise.circle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(vm.totalScore >= 70 ? Color.App.vocabulary : Color.App.accentBlue)
            }
            .padding(.bottom, 24)

            Text(vm.totalScore >= 70 ? LocalizationManager.shared.t("grammar.completeTitle") : LocalizationManager.shared.t("grammar.needMoreEffort"))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .padding(.bottom, 6)

            Text(vm.topic.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
                .padding(.bottom, 32)

            // Score breakdown card
            VStack(spacing: 0) {
                ScoreRow(label: LocalizationManager.shared.t("grammar.theory"), icon: "book.fill",
                         score: vm.stepScores[0], max: 10, color: Color.App.grammar)
                Divider().padding(.horizontal, 20)
                ScoreRow(label: LocalizationManager.shared.t("grammar.errorCorr"), icon: "pencil.line",
                         score: vm.stepScores[1], max: 30, color: Color.App.accentRed)
                Divider().padding(.horizontal, 20)
                ScoreRow(label: LocalizationManager.shared.t("grammar.buildSent"), icon: "square.grid.2x2",
                         score: vm.stepScores[2], max: 30, color: Color.App.accentBlue)
                Divider().padding(.horizontal, 20)
                ScoreRow(label: LocalizationManager.shared.t("grammar.fillBlankLabel"), icon: "textformat.abc",
                         score: vm.stepScores[3], max: 30, color: Color.App.vocabulary)
                Divider().padding(.horizontal, 20)
                // Total
                HStack {
                    Text(LocalizationManager.shared.t("grammar.totalScore")).font(.system(size: 13, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                    Spacer()
                    Text("\(vm.totalScore) / 100")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(vm.totalScore >= 70 ? Color.App.grammar : Color.App.accentRed)
                }
                .padding(20)
            }
            .background(Color.App.surface)
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            .padding(.horizontal, 20)

            Spacer()

            // Actions
            VStack(spacing: 12) {
                Button(action: { dismiss() }) {
                    Text(vm.totalScore >= 70 ? LocalizationManager.shared.t("grammar.finish") : LocalizationManager.shared.t("grammar.retryLater"))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 18)
                        .background(vm.totalScore >= 70 ? Color.App.grammar : Color.App.vocabulary)
                        .cornerRadius(16)
                        .shadow(color: Color.App.grammar.opacity(0.3), radius: 10, x: 0, y: 4)
                }
            }
            .padding(.horizontal, 20).padding(.bottom, 32)
        }
        .navigationBarHidden(true)
        .onAppear { ScreenLogger.log("GrammarResultView", details: vm.topic.title) }
    }
}

struct ScoreRow: View {
    let label: String
    let icon: String
    let score: Int
    let max: Int
    let color: Color

    var progress: Double { Double(score) / Double(max) }

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(color)
                .frame(width: 22)

            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textPrimary)

            Spacer()

            // Mini progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.App.background).frame(height: 6)
                    Capsule().fill(color)
                        .frame(width: geo.size.width * progress, height: 6)
                }
            }
            .frame(width: 60, height: 6)

            Text("\(score)/\(max)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }
}
