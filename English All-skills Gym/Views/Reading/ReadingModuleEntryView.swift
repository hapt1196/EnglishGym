import SwiftUI
import SwiftData

// MARK: - Reading Module Entry View

/// Entry point cho Reading module - hiển thị categories với expandable cards.
/// Giống WritingModuleEntryView - Quick Start + expandable categories.
struct ReadingModuleEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ReadingCategory.displayOrder) private var categories: [ReadingCategory]

    @State private var selectedArticle: ReadingArticle?
    @State private var expandedCategoryID: String?

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if categories.isEmpty {
                EmptyStateView(
                    icon: "book.closed",
                    title: "reading.noData".localized(),
                    message: "reading.loading".localized()
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Quick Start button
                        quickStartButton

                        // Category cards
                        ForEach(categories) { category in
                            ReadingCategoryExpandableCard(
                                category: category,
                                isExpanded: expandedCategoryID == category.id,
                                onToggle: {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        if expandedCategoryID == category.id {
                                            expandedCategoryID = nil
                                        } else {
                                            expandedCategoryID = category.id
                                        }
                                    }
                                },
                                onSelectArticle: { article in
                                    selectedArticle = article
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .navigationTitle("reading.title".localized())
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(item: $selectedArticle) { article in
            ReadingDrillView(
                article: article,
                onDismiss: { selectedArticle = nil }
            )
        }
        .onAppear {
            ScreenLogger.log("ReadingModuleEntryView")
            seedReadingDataIfNeeded()
        }
    }

    // MARK: - Quick Start Button

    private var quickStartButton: some View {
        Button(action: startQuickExercise) {
            HStack(spacing: 10) {
                Image(systemName: "play.fill")
                    .font(.system(size: 14, weight: .bold))
                Text("reading.quickStart".localized())
                    .font(.system(size: 16, weight: .bold))
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.App.reading)
            .cornerRadius(16)
            .shadow(color: Color.App.reading.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Seed Data

    private func seedReadingDataIfNeeded() {
        let seedingService = ReadingDataSeedingService(modelContext: modelContext)
        seedingService.seedIfNeeded()
    }

    // MARK: - Quick Start

    private func startQuickExercise() {
        // Lấy article đầu tiên từ category đầu tiên
        guard let firstCategory = categories.first,
              let firstArticle = firstCategory.articles.sorted(by: { $0.difficultyLevel < $1.difficultyLevel }).first else { return }
        selectedArticle = firstArticle
    }
}

// MARK: - Reading Category Expandable Card

private struct ReadingCategoryExpandableCard: View {
    let category: ReadingCategory
    let isExpanded: Bool
    let onToggle: () -> Void
    let onSelectArticle: (ReadingArticle) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Card header
            Button(action: onToggle) {
                HStack(spacing: 16) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color(hex: category.colorHex).opacity(0.12))
                            .frame(width: 56, height: 56)

                        Image(systemName: category.iconName)
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: category.colorHex))
                    }

                    // Info
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.title)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)

                        Text(category.subtitle)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color.App.textSecondary)
                            .lineLimit(2)

                        HStack(spacing: 16) {
                            Label {
                                Text("\(category.articles.count) ")
                                    .fontWeight(.medium)
                                + Text("bài")
                            } icon: { Image(systemName: "doc.text") }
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
                .cornerRadius(20)
            }
            .buttonStyle(PlainButtonStyle())

            // Expanded article list
            if isExpanded {
                VStack(spacing: 0) {
                    ForEach(Array(sortedArticles.enumerated()), id: \.element.id) { index, article in
                        VStack(spacing: 0) {
                            ArticleRowView(
                                article: article,
                                categoryColor: Color(hex: category.colorHex),
                                isLast: index == sortedArticles.count - 1,
                                onTap: { onSelectArticle(article) }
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

    private var sortedArticles: [ReadingArticle] {
        category.articles.sorted { $0.difficultyLevel < $1.difficultyLevel }
    }
}

// MARK: - Article Row View

private struct ArticleRowView: View {
    let article: ReadingArticle
    let categoryColor: Color
    let isLast: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Difficulty indicator
                VStack(spacing: 3) {
                    ForEach(1...5, id: \.self) { level in
                        Circle()
                            .fill(level <= article.difficultyLevel ? categoryColor : Color.App.textSecondary.opacity(0.2))
                            .frame(width: 5, height: 5)
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(article.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Color.App.textPrimary)

                    Text(article.teaser)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                        .lineLimit(2)

                    HStack(spacing: 12) {
                        // Time
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.system(size: 11))
                            Text("\(article.estimatedMinutes) min")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundColor(Color.App.textSecondary)

                        // Score if completed
                        if article.isCompleted {
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 11))
                                Text("\(article.bestScore)%")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundColor(Color.App.listening)
                        }
                    }
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(categoryColor)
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

// MARK: - Empty State View

private struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Color.App.reading.opacity(0.4))

            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)

            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    NavigationStack {
        ReadingModuleEntryView()
    }
}
