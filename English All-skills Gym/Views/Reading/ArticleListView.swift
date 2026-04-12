import SwiftUI
import SwiftData

// MARK: - Article List View (Tầng 2)

struct ArticleListView: View {
    let category: ReadingCategory
    @Environment(\.modelContext) private var modelContext

    private var sortedArticles: [ReadingArticle] {
        category.articles.sorted { ($0.difficultyLevel) < ($1.difficultyLevel) }
    }

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text(category.title.uppercased())
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: category.colorHex))
                        Text("reading.articleList".localized())
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                        Text(category.subtitle)
                            .font(.system(size: 15))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .padding(.top, 8)

                    if sortedArticles.isEmpty {
                        EmptyStateView(
                            icon: "doc.text",
                            title: "reading.noArticles".localized(),
                            message: "reading.moreComing".localized()
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.top, 40)
                    } else {
                        ForEach(sortedArticles) { article in
                            NavigationLink(destination: ArticleDetailView(article: article)) {
                                ArticleCard(article: article, categoryColor: Color(hex: category.colorHex))
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            ScreenLogger.log("ArticleListView", details: category.title)
        }
    }
}

// MARK: - Article Card

struct ArticleCard: View {
    let article: ReadingArticle
    let categoryColor: Color

    var body: some View {
        HStack(spacing: 16) {
            // Cover image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(categoryColor.opacity(0.1))
                    .frame(width: 80, height: 80)

                Image(systemName: "doc.text.fill")
                    .font(.system(size: 28))
                    .foregroundColor(categoryColor)
            }

            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(article.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)
                    .lineLimit(2)

                Text(article.teaser)
                    .font(.system(size: 13))
                    .foregroundColor(Color.App.textSecondary)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    // Difficulty
                    DifficultyBadge(level: article.difficultyLevel)

                    // Time
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 11))
                        Text("\(article.estimatedMinutes) min")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(Color.App.textSecondary)

                    // Score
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

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.textSecondary.opacity(0.5))
        }
        .padding(16)
        .background(Color.App.surface)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Difficulty Badge

struct DifficultyBadge: View {
    let level: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { i in
                Circle()
                    .fill(i <= level ? difficultyColor : Color.App.textSecondary.opacity(0.2))
                    .frame(width: 6, height: 6)
            }
        }
    }

    private var difficultyColor: Color {
        switch level {
        case 1: return Color.App.listening
        case 2: return Color.App.reading
        case 3: return Color.App.vocabulary
        case 4: return Color.App.writing
        case 5: return Color.App.grammar
        default: return Color.App.textSecondary
        }
    }
}

#Preview {
    NavigationStack {
        ArticleListView(category: ReadingCategory(
            id: "cat_space",
            title: "Space & Astronomy",
            subtitle: "Journey beyond the stars",
            iconName: "sparkles",
            colorHex: "#5E5CE6",
            displayOrder: 1
        ))
    }
}
