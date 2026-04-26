import SwiftUI

// MARK: - Reading Result View

/// Màn hình kết quả sau khi hoàn thành bài reading.
/// Giống WritingResultView.
struct ReadingResultView: View {
    let result: ReadingDrillResult
    let onDismiss: () -> Void

    @State private var showDetailedScores = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 24) {
                    // Success icon
                    ZStack {
                        Circle()
                            .fill(Color.App.reading.opacity(0.15))
                            .frame(width: 120, height: 120)

                        Image(systemName: result.allPassed ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                            .font(.system(size: 56))
                            .foregroundColor(result.allPassed ? Color.App.listening : Color.App.grammar)
                    }
                    .padding(.top, 40)

                    // Title
                    Text(result.allPassed ? "reading.wellDone".localized() : "reading.keepPracticing".localized())
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Color.App.textPrimary)

                    // Score
                    VStack(spacing: 8) {
                        Text("reading.score".localized())
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)

                        Text("\(result.totalScore)%")
                            .font(.system(size: 64, weight: .heavy))
                            .foregroundColor(scoreColor)
                    }

                    // Article info
                    Text(result.article.title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    // Station breakdown
                    stationBreakdownCard

                    Spacer(minLength: 40)
                }
                .padding(.horizontal, 20)
            }

            // Finish button
            Button(action: onDismiss) {
                Text("shared.finish".localized())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.App.reading)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color.App.background.ignoresSafeArea())
        .onAppear { ScreenLogger.log("ReadingResultView", details: result.article.title) }
    }

    // MARK: - Score Color

    private var scoreColor: Color {
        if result.totalScore >= 80 { return Color.App.listening }
        if result.totalScore >= 60 { return Color.App.reading }
        return Color.App.grammar
    }

    // MARK: - Station Breakdown

    private var stationBreakdownCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("reading.stationBreakdown".localized())
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary)
                .tracking(1)

            // Station 1 - Scanning
            stationRow(
                station: "reading.scanning".localized(),
                score: result.scanningScore,
                color: Color(hex: ReadingDrillViewModel.Station.scanning.colorHex)
            )

            // Station 2 - Skimming
            stationRow(
                station: "reading.skimming".localized(),
                score: result.skimmingScore,
                color: Color(hex: ReadingDrillViewModel.Station.skimming.colorHex)
            )

            // Station 3 - Reference
            stationRow(
                station: "reading.reference".localized(),
                score: result.referenceScore,
                color: Color(hex: ReadingDrillViewModel.Station.reference.colorHex)
            )

            // Station 4 - Comprehension
            stationRow(
                station: "reading.comprehension".localized(),
                score: result.comprehensionScore,
                color: Color(hex: ReadingDrillViewModel.Station.comprehension.colorHex)
            )
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
    }

    private func stationRow(station: String, score: Int, color: Color) -> some View {
        HStack(spacing: 12) {
            // Color indicator
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(station)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textPrimary)

            Spacer()

            // Score badge
            HStack(spacing: 4) {
                if score >= 70 {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color.App.listening)
                }

                Text("\(score)%")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(score >= 70 ? Color.App.listening : Color.App.grammar)
            }
        }
    }
}
