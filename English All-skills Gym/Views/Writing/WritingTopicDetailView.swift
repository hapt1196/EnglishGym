import SwiftUI

// MARK: - Writing Topic Detail View

struct WritingTopicDetailView: View {
    let topic: WritingTopic
    @Environment(\.dismiss) private var dismiss

    @State private var selectedExercise: WritingExercise?

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Nav header
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text("shared.back").localized()
                                .font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundColor(Color.App.textPrimary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.vertical, 16)

                ScrollView {
                    VStack(spacing: 24) {
                        // Topic header card
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color(hex: topic.colorHex).opacity(0.12))
                                    .frame(width: 80, height: 80)

                                Image(systemName: topic.iconName)
                                    .font(.system(size: 36))
                                    .foregroundColor(Color(hex: topic.colorHex))
                            }

                            Text(topic.title)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color.App.textPrimary)
                                .multilineTextAlignment(.center)

                            Text(topic.subtitle)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color.App.textSecondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)

                            HStack(spacing: 16) {
                                HStack(spacing: 4) {
                                    Image(systemName: "clock").font(.system(size: 12))
                                    Text("\(topic.estimatedMinutes)m").font(.system(size: 13, weight: .medium))
                                    Text("writing.min").localized().font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(Color.App.textSecondary)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(Color.App.background)
                                .cornerRadius(20)

                                HStack(spacing: 4) {
                                    Image(systemName: "star.fill").font(.system(size: 12))
                                    Text("shared.level").localized().font(.system(size: 13, weight: .medium))
                                    Text(" \(topic.difficultyLevel)").font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(Color.App.textSecondary)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(Color.App.background)
                                .cornerRadius(20)

                                HStack(spacing: 4) {
                                    Image(systemName: "list.bullet").font(.system(size: 12))
                                    Text("\(topic.exercises.count) ").font(.system(size: 13, weight: .medium))
                                    Text("writing.drillsCount").localized().font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(Color.App.textSecondary)
                                .padding(.horizontal, 12).padding(.vertical, 6)
                                .background(Color.App.background)
                                .cornerRadius(20)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(28)
                        .background(Color.App.surface)
                        .cornerRadius(24)
                        .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 6)

                        // Exercise list
                        VStack(alignment: .leading, spacing: 12) {
                            Text("writing.drills").localized()
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color.App.textSecondary)
                                .textCase(.uppercase)
                                .padding(.horizontal, 4)

                            ForEach(topic.exercises) { exercise in
                                ExerciseRowView(
                                    exercise: exercise,
                                    colorHex: topic.colorHex,
                                    onTap: {
                                        selectedExercise = exercise
                                    }
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(item: $selectedExercise) { exercise in
            WritingDrillView(
                exercise: exercise,
                onDismiss: {
                    selectedExercise = nil
                }
            )
        }
        .onAppear { ScreenLogger.log("WritingTopicDetailView", details: topic.title) }
    }

}

// MARK: - Exercise Row

private struct ExerciseRowView: View {
    let exercise: WritingExercise
    let colorHex: String
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                VStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(Color(hex: WritingStationType(rawValue: i + 1)?.colorHex ?? "#ccc"))
                            .frame(width: 6, height: 6)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(exercise.prompt)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(16)
            .background(Color.App.surface)
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
