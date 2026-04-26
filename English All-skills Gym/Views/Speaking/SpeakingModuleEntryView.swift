import SwiftUI
import SwiftData

// MARK: - Speaking Module Entry View

/// Entry point cho Speaking module — hiển thị danh sách lessons từ JSON.
/// UX: Quick Start 1-tap + lesson cards mở rộng inline.
struct SpeakingModuleEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var lessons: [Lesson] = []
    @State private var isLoading = true
    @State private var expandedLessonID: String?
    @State private var selectedLesson: Lesson?

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if isLoading {
                ProgressView()
                    .scaleEffect(1.2)
            } else if lessons.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .navigationTitle("speaking.title".localized())
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(item: $selectedLesson) { lesson in
            SpeakingPracticeView(
                lesson: lesson,
                modelContext: modelContext
            )
        }
        .onAppear {
            ScreenLogger.log("SpeakingModuleEntryView")
            loadLessons()
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Quick Start button
                quickStartButton

                // Lesson cards
                ForEach(lessons) { lesson in
                    SpeakingLessonExpandableCard(
                        lesson: lesson,
                        isExpanded: expandedLessonID == lesson.id,
                        onToggle: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                if expandedLessonID == lesson.id {
                                    expandedLessonID = nil
                                } else {
                                    expandedLessonID = lesson.id
                                }
                            }
                        },
                        onSelectLesson: { lesson in
                            selectedLesson = lesson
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
                Text("speaking.quickStart".localized())
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.App.speaking)
            .cornerRadius(16)
            .shadow(color: Color.App.speaking.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "mic.fill")
                .font(.system(size: 48))
                .foregroundColor(Color.App.speaking.opacity(0.4))

            Text("speaking.empty".localized())
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Text("speaking.checkLater".localized())
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textSecondary.opacity(0.7))
        }
    }

    // MARK: - Load Data

    private func loadLessons() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = JSONLoader.shared.getLessons(for: "speaking")
            DispatchQueue.main.async {
                self.lessons = loaded
                self.isLoading = false
            }
        }
    }

    // MARK: - Quick Start

    private func startQuickExercise() {
        guard let firstLesson = lessons.first else { return }
        selectedLesson = firstLesson
    }
}

// MARK: - Lesson Expandable Card

private struct SpeakingLessonExpandableCard: View {
    let lesson: Lesson
    let isExpanded: Bool
    let onToggle: () -> Void
    let onSelectLesson: (Lesson) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Card header
            Button(action: onToggle) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color.App.speaking.opacity(0.12))
                            .frame(width: 56, height: 56)

                        Image(systemName: "mic.fill")
                            .font(.system(size: 24))
                            .foregroundColor(Color.App.speaking)
                    }

                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(lesson.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)

                        Text(lesson.category)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                            .lineLimit(2)

                        HStack(spacing: 16) {
                            Label {
                                Text("4 ").fontWeight(.medium) + Text("stages")
                            } icon: { Image(systemName: "list.number") }
                        }
                        .font(.system(size: 12))
                        .foregroundColor(Color.App.textSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color.App.textSecondary)
                }
                .padding(20)
                .background(Color.App.surface)
                .cornerRadius(20, corners: isExpanded ? [.topLeft, .topRight] : .allCorners)
            }
            .buttonStyle(PlainButtonStyle())

            // Expanded lesson detail
            if isExpanded {
                VStack(spacing: 0) {
                    lessonDetailRow(
                        icon: "character.cursor.ibeam",
                        title: "Words",
                        count: lesson.content.speakingStages?.stage1Words.count ?? 0
                    )
                    Divider().padding(.leading, 72).padding(.horizontal, 20)

                    lessonDetailRow(
                        icon: "text.word.spacing",
                        title: "Chunks",
                        count: lesson.content.speakingStages?.stage2Chunks.count ?? 0
                    )
                    Divider().padding(.leading, 72).padding(.horizontal, 20)

                    lessonDetailRow(
                        icon: "text.alignleft",
                        title: "Sentences",
                        count: lesson.content.speakingStages?.stage3Sentences.count ?? 0
                    )
                    Divider().padding(.leading, 72).padding(.horizontal, 20)

                    lessonDetailRow(
                        icon: "text.quote",
                        title: "Monologue",
                        count: 1
                    )

                    // Start button
                    Button(action: { onSelectLesson(lesson) }) {
                        HStack(spacing: 8) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 12, weight: .bold))
                            Text("speaking.startPractice".localized())
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.App.speaking)
                        .cornerRadius(12)
                    }
                    .padding(20)
                }
                .background(Color.App.surface.opacity(0.5))
                .cornerRadius(20, corners: [.bottomLeft, .bottomRight])
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func lessonDetailRow(icon: String, title: String, count: Int) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(Color.App.speaking)
                .frame(width: 40)

            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color.App.textPrimary)

            Spacer()

            Text("\(count)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
    }
}

#Preview {
    NavigationStack {
        SpeakingModuleEntryView()
    }
}
