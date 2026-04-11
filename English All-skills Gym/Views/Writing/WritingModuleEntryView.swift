import SwiftUI

// MARK: - Writing Module Entry View

/// Entry point cho Writing module — hiển thị danh sách topics từ JSON.
/// Hoạt động độc lập với SwiftData (dùng Codable models).
struct WritingModuleEntryView: View {
    @State private var topics: [WritingTopic] = []
    @State private var isLoading = true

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
        .navigationTitle(LocalizationManager.shared.t("writing.title"))
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            ScreenLogger.log("WritingModuleEntryView")
            loadTopics()
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                // Header
                writingHeader

                // Topic cards
                ForEach(topics) { topic in
                    NavigationLink(destination: WritingTopicDetailView(topic: topic)) {
                        WritingTopicCard(topic: topic)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Header

    private var writingHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "pencil.and.outline")
                    .font(.system(size: 16, weight: .bold))
                Text("writing.drill").localized()
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(Color.App.writing)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Color.App.writing.opacity(0.1))
            .cornerRadius(20)

            Text("writing.desc").localized()
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 8)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "text.alignleft")
                .font(.system(size: 48))
                .foregroundColor(Color.App.writing.opacity(0.4))

            Text("writing.empty").localized()
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Text("writing.checkLater").localized()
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
}

// MARK: - Topic Card

private struct WritingTopicCard: View {
    let topic: WritingTopic

    var body: some View {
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

                // Metadata row
                HStack(spacing: 12) {
                    Label {
                        Text("\(topic.estimatedMinutes)m")
                            .font(.system(size: 12, weight: .medium))
                        Text("writing.min").localized()
                            .font(.system(size: 12, weight: .medium))
                    } icon: { Image(systemName: "clock") }
                    Label {
                        Text("writing.levelShort").localized()
                            .font(.system(size: 12, weight: .medium))
                        Text(" \(topic.difficultyLevel)")
                            .font(.system(size: 12, weight: .medium))
                    } icon: { Image(systemName: "star.fill") }
                    Label {
                        Text("\(topic.exercises.count) ")
                            .font(.system(size: 12, weight: .medium))
                        Text("writing.drillsCount").localized()
                            .font(.system(size: 12, weight: .medium))
                    } icon: { Image(systemName: "list.bullet") }
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }
}
