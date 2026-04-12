import SwiftUI

// MARK: - Writing Result View

struct WritingResultView: View {
    let result: WritingDrillResult
    let exercise: WritingExercise
    let onDismiss: () -> Void

    @State private var showConfetti = false
    @State private var assembledParagraph: String = ""
    @State private var isAssembled = false
    @State private var paragraphScale: CGFloat = 1.0

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Trophy section
                trophySection

                // Score breakdown
                scoreBreakdownCard

                // User's paragraph (if block building was done)
                if !result.station4Answers.isEmpty {
                    paragraphSection
                }

                // Sample answer (if available)
                if let sample = result.sampleAnswer {
                    sampleAnswerSection(sample)
                }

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
            ScreenLogger.log("WritingResultView")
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

            Text(result.allPassed ? "writing.wellDone".localized() : Text(result.grade.encouragementMessage))
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)

            Text(exercise.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textSecondary)

            // Score badge
            HStack(spacing: 4) {
                Text("\(result.totalScore)")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(hex: result.grade.colorHex))

                Text(" / ")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(hex: result.grade.colorHex))

                Text("100")
                    .font(.system(size: 48, weight: .black))
                    .foregroundColor(Color(hex: result.grade.colorHex))

                Text("writing.score").localized()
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
                Text("writing.stationBreakdown").localized()
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)
                Spacer()
                Text("\(result.passedStationsCount)/4 ")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
                Text("writing.passed").localized()
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(.horizontal, 20).padding(.vertical, 14)

            Divider().padding(.horizontal, 20)

            // Station rows
            stationRow(
                icon: "textformat.abc",
                station: "writing.station1".localized(),
                answer: result.station1Answer,
                passed: result.station1Result.passed,
                colorHex: WritingStationType.translation.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "arrow.up.right.circle",
                station: "writing.station2".localized(),
                answer: result.station2Answer,
                passed: result.station2Result.passed,
                colorHex: WritingStationType.expansion.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "arrow.triangle.2.circlepath",
                station: "writing.station3".localized(),
                answer: result.station3Answer,
                passed: result.station3Result.passed,
                colorHex: WritingStationType.paraphrasing.colorHex
            )

            Divider().padding(.horizontal, 20)

            stationRow(
                icon: "square.stack.3d.up",
                station: "writing.station4".localized(),
                answer: result.station4Answers.joined(separator: " | "),
                passed: result.station4Result.passed,
                colorHex: WritingStationType.blockBuilding.colorHex
            )
        }
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    private func stationRow(icon: String, station: String, answer: String, passed: Bool, colorHex: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color(hex: colorHex))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(station)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.App.textPrimary)

                if !answer.isEmpty {
                    Text("\"\(answer.prefix(60))\(answer.count > 60 ? "..." : "")\"")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            Image(systemName: passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(passed ? Color.App.accentGreen : Color.App.accentRed)
        }
        .padding(.horizontal, 20).padding(.vertical, 14)
    }

    // MARK: - Paragraph Section

    private var paragraphSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("writing.paragraph").localized()
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)

                Spacer()

                Text(" \(result.combinedParagraph.wordCount) ")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
                Text("writing.words").localized()
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)
            }

            Text(result.combinedParagraph)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                .lineSpacing(6)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.surface)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            result.station4Result.passed ? Color.App.accentGreen : Color.App.accentRed,
                            lineWidth: 1.5
                        )
                )
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    // MARK: - Sample Answer Section

    private func sampleAnswerSection(_ sample: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("writing.sampleAnswer").localized()
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
                    .textCase(.uppercase)

                Spacer()

                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color.App.vocabulary)
            }

            Text(sample)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.App.textPrimary)
                .lineSpacing(6)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.App.vocabulary.opacity(0.08))
                .cornerRadius(12)
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    // MARK: - Finish Button

    private var finishButton: some View {
        Button(action: onDismiss) {
            Text("shared.finish").localized()
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(Color.App.writing)
                .cornerRadius(16)
        }
        .padding(.top, 8)
    }
}

