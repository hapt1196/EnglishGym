import SwiftUI
import SwiftData

// MARK: - Listening Result View

struct ListeningResultView: View {
    let result: ListeningDrillResult
    let topicTitle: String
    let onDismiss: () -> Void

    @Environment(\.modelContext) private var modelContext
    @State private var showConfetti = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Trophy section
                trophySection

                // Score breakdown
                scoreBreakdownCard

                // Finish button
                finishButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 40)
        }
        .background(Color.App.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .onAppear {
            ScreenLogger.log("ListeningResultView", details: topicTitle)
            logSession()
            if result.allPassed {
                showConfetti = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    showConfetti = false
                }
            }
        }
        .overlay {
            if showConfetti {
                ConfettiView()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
    }

    // MARK: - Trophy Section

    private var trophySection: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color(hex: result.grade.colorHex).opacity(0.12))
                    .frame(width: 120, height: 120)

                Image(systemName: result.allPassed ? "trophy.fill" : "arrow.clockwise.circle.fill")
                    .font(.system(size: 54))
                    .foregroundColor(Color(hex: result.grade.colorHex))
            }

            Text(result.allPassed ? "listening.wellDone".localized() : Text(result.grade.encouragementMessage))
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)

            Text(topicTitle)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textSecondary)

            // Score badge
            HStack(spacing: 8) {
                Text("\(result.totalScore)")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(hex: result.grade.colorHex))

                Text("listening.score".localized())
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .padding(.top, 12)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Score Breakdown Card

    private var scoreBreakdownCard: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("listening.stationBreakdown".localized())
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
                Spacer()
                Text("\(result.passedStationsCount)/4 \(LocalizationManager.shared.t("listening.passed"))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(.horizontal, 20).padding(.vertical, 14)

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "waveform",
                station: "listening.station1".localized(),
                score: result.station1Result.score,
                passed: result.station1Result.passed,
                colorHex: ListeningStationType.microDictation.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "magnifyingglass",
                station: "listening.station2".localized(),
                score: result.station2Result.score,
                passed: result.station2Result.passed,
                colorHex: ListeningStationType.transcriptDetective.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "map",
                station: "listening.station3".localized(),
                score: result.station3Result.score,
                passed: result.station3Result.passed,
                colorHex: ListeningStationType.visualMapping.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "text.alignleft",
                station: "listening.station4".localized(),
                score: result.station4Result.score,
                passed: result.station4Result.passed,
                colorHex: ListeningStationType.summaryGapfill.colorHex
            )
        }
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    private func stationRow(icon: String, station: String, score: Int, passed: Bool, colorHex: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: colorHex))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(station)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)

                Text("\(score)/100")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }

            Spacer()

            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(passed ? Color.App.accentGreen : Color.App.accentRed)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }

    // MARK: - Finish Button

    private var finishButton: some View {
        Button(action: onDismiss) {
            Text("listening.finish".localized())
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Color.App.listening)
                .cornerRadius(16)
        }
        .padding(.top, 8)
    }

    // MARK: - Logging

    private func logSession() {
        ProgressTrackingService.shared.completeSession(
            modelContext: modelContext,
            skillName: "Listening",
            lessonId: result.drillID,
            score: Double(result.totalScore),
            timeSpentInSeconds: 0,
            totalQuestions: 4,
            correctAnswers: result.passedStationsCount
        )
    }
}
