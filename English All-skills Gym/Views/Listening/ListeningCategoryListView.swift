import SwiftUI

// MARK: - Listening Category List View (chứa danh sách topics & drills)

struct ListeningCategoryListView: View {
    let listeningCategory: ListeningCategory
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDrill: ListeningDrill?

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Category header
                    categoryHeader

                    // Topics
                    ForEach(listeningCategory.topics) { topic in
                        topicSection(topic)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            ScreenLogger.log("ListeningCategoryListView", details: listeningCategory.title)
        }
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $selectedDrill) { drill in
            ListeningDrillView(
                drill: drill,
                topic: listeningCategory.topics.first { $0.drills.contains { $0.id == drill.id } } ?? listeningCategory.topics[0],
                onDismiss: { selectedDrill = nil }
            )
        }
    }

    // MARK: - Category Header

    private var categoryHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.App.listening.opacity(0.12))
                    .frame(width: 80, height: 80)

                Image(systemName: "waveform")
                    .font(.system(size: 36))
                    .foregroundColor(Color.App.listening)
            }

            Text(listeningCategory.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
                .multilineTextAlignment(.center)

            HStack(spacing: 16) {
                metadataChip(icon: "clock", text: LocalizationManager.shared.t("listening.varies"))
                metadataChip(icon: "headphones", text: "\(listeningCategory.topics.count) \(LocalizationManager.shared.t("listening.topics"))")
                metadataChip(icon: "star.fill", text: LocalizationManager.shared.t("listening.allLevels"))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .background(Color.App.surface)
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 6)
        .padding(.top, 8)
    }

    // MARK: - Topic Section

    private func topicSection(_ topic: ListeningTopic) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(topic.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                Spacer()
            }

            ForEach(topic.drills) { drill in
                ListeningDrillRow(
                    drill: drill,
                    topic: topic,
                    onTap: { selectedDrill = drill }
                )
            }
        }
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    // MARK: - Helpers

    private func metadataChip(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 12))
            Text(text)
                .font(.system(size: 13, weight: .medium))
        }
        .foregroundColor(Color.App.textSecondary)
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color.App.background)
        .cornerRadius(20)
    }
}

// MARK: - Listening Drill Row

private struct ListeningDrillRow: View {
    let drill: ListeningDrill
    let topic: ListeningTopic
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                VStack(spacing: 4) {
                    ForEach(1...4, id: \.self) { i in
                        Circle()
                            .fill(Color(hex: ListeningStationType(rawValue: i)?.colorHex ?? "#ccc"))
                            .frame(width: 6, height: 6)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(drill.drillType.stationType.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(drill.drillType.stationType.instruction)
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
            .background(Color.App.background)
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}
