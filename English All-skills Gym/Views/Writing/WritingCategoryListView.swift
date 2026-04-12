import SwiftUI

// MARK: - Writing Category List View

struct WritingCategoryListView: View {
    let topics: [WritingTopic]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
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

                // Title section
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("writing.badge").localized()
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color.App.writing)

                        Text("writing.precision").localized()
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20).padding(.bottom, 20)

                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(topics) { topic in
                            NavigationLink(destination: WritingTopicDetailView(topic: topic)) {
                                WritingCategoryCard(topic: topic)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear { ScreenLogger.log("WritingCategoryListView") }
    }
}

// MARK: - Category Card

private struct WritingCategoryCard: View {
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

                HStack(spacing: 12) {
                    Label {
                        Text("\(topic.estimatedMinutes) m")
                        Text("writing.min").localized()
                    } icon: { Image(systemName: "clock") }
                    Label {
                        Text("writing.levelShort").localized()
                        Text("\(topic.difficultyLevel)")
                    } icon: { Image(systemName: "star.fill") }
                    Label {
                        Text("\(topic.exercises.count) ")
                        Text("writing.drillsCount").localized()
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
