import SwiftUI

// MARK: - Writing Module Entry View

/// Entry point cho Writing module — hiển thị danh sách topics từ JSON.
/// Hoạt động độc lập với SwiftData (dùng Codable models).
/// UX: Quick Start 1-tap + topic cards mở rộng inline.
struct WritingModuleEntryView: View {
    @State private var topics: [WritingTopic] = []
    @State private var isLoading = true
    @State private var expandedTopicID: String?
    @State private var selectedExercise: WritingExercise?

    private let seedingService = WritingDataSeedingService.shared

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if isLoading {
                ProgressView()
                    .scaleEffect(1.2)
            } else if topics.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .navigationTitle("writing.title".localized())
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(item: $selectedExercise) { exercise in
            WritingDrillView(
                exercise: exercise,
                onDismiss: { selectedExercise = nil }
            )
        }
        .onAppear {
            ScreenLogger.log("WritingModuleEntryView")
            loadTopics()
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Quick Start button
                quickStartButton

                // Topic cards
                ForEach(topics) { topic in
                    WritingTopicExpandableCard(
                        topic: topic,
                        isExpanded: expandedTopicID == topic.id,
                        onToggle: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                if expandedTopicID == topic.id {
                                    expandedTopicID = nil
                                } else {
                                    expandedTopicID = topic.id
                                }
                            }
                        },
                        onSelectExercise: { exercise in
                            selectedExercise = exercise
                        }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Quick Start Button

    private var quickStartButton: some View {
        Button(action: startQuickExercise) {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                    .font(.system(size: 14, weight: .bold))
                Text("writing.quickStart".localized())
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.App.writing)
            .cornerRadius(16)
            .shadow(color: Color.App.writing.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.alignleft")
                .font(.system(size: 48))
                .foregroundColor(Color.App.writing.opacity(0.4))

            Text("writing.empty".localized())
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Text("writing.checkLater".localized())
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textSecondary.opacity(0.7))
        }
    }

    // MARK: - Load Data

    private func loadTopics() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = seedingService.loadTopics()
            DispatchQueue.main.async {
                self.topics = loaded
                self.isLoading = false
            }
        }
    }

    // MARK: - Quick Start

    private func startQuickExercise() {
        // Lấy bài đầu tiên của topic đầu tiên
        guard let firstTopic = topics.first,
              let firstExercise = firstTopic.exercises.first else { return }
        selectedExercise = firstExercise
    }
}

// MARK: - Topic Expandable Card

private struct WritingTopicExpandableCard: View {
    let topic: WritingTopic
    let isExpanded: Bool
    let onToggle: () -> Void
    let onSelectExercise: (WritingExercise) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Card header (always visible)
            Button(action: onToggle) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color(hex: topic.colorHex).opacity(0.12))
                            .frame(width: 56, height: 56)

                        Image(systemName: topic.iconName)
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: topic.colorHex))
                    }

                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(topic.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)

                        Text(topic.subtitle)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                            .lineLimit(2)

                        HStack(spacing: 16) {
                            Label {
                                Text("\(topic.estimatedMinutes) ").fontWeight(.medium) + Text("phút")
                            } icon: { Image(systemName: "clock") }
                            Label {
                                Text("\(topic.exercises.count) ").fontWeight(.medium) + Text("bài")
                            } icon: { Image(systemName: "list.bullet") }
                        }
                        .font(.system(size: 12))
                        .foregroundColor(Color.App.textSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)
                        .rotationEffect(.degrees(isExpanded ? 0 : 0))
                }
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(20, corners: isExpanded ? [.topLeft, .topRight] : .allCorners)
            }
            .buttonStyle(PlainButtonStyle())

            // Expanded exercise list
            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(Array(topic.exercises.enumerated()), id: \.element.id) { index, exercise in
                        VStack(spacing: 0) {
                            ExerciseRowView(
                                exercise: exercise,
                                colorHex: topic.colorHex,
                                stationColors: WritingStationType.allCases.map { $0.colorHex },
                                isLast: index == topic.exercises.count - 1,
                                onTap: { onSelectExercise(exercise) }
                            )
                        }
                    }
                }
                .background(Color.App.surface.opacity(0.5))
                .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Exercise Row

private struct ExerciseRowView: View {
    let exercise: WritingExercise
    let colorHex: String
    let stationColors: [String]
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Station dots
                VStack(spacing: 5) {
                    ForEach(0..<4, id: \.self) { i in
                        Circle()
                            .fill(Color(hex: stationColors[i]))
                            .frame(width: 6, height: 6)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(exercise.prompt)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(2)
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(Color(hex: colorHex))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
        .buttonStyle(PlainButtonStyle())

        if !isLast {
            Divider()
                .padding(.leading, 52)
                .padding(.horizontal, 20)
        }
    }
}
