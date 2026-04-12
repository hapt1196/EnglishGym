import SwiftUI
import SwiftData

// MARK: - Reading Category List View (Tầng 1)

struct ReadingCategoryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ReadingCategory.displayOrder) private var categories: [ReadingCategory]

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("reading.badge".localized())
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color.App.reading)
                        Text("reading.title".localized())
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                    }
                    .padding(.top, 8)

                    if categories.isEmpty {
                        EmptyStateView(
                            icon: "book.closed",
                            title: "reading.noData".localized(),
                            message: "reading.loading".localized()
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(categories) { category in
                                NavigationLink(destination: ArticleListView(category: category)) {
                                    ReadingCategoryCard(category: category)
                                }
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
            ScreenLogger.log("ReadingCategoryListView")
            seedReadingDataIfNeeded()
        }
    }

    private func seedReadingDataIfNeeded() {
        let seedingService = ReadingDataSeedingService(modelContext: modelContext)
        seedingService.seedIfNeeded()
    }
}

// MARK: - Reading Category Card

struct ReadingCategoryCard: View {
    let category: ReadingCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: category.colorHex).opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: category.iconName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(Color(hex: category.colorHex))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(category.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)

                Text(category.subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)

                // Article count
                HStack(spacing: 4) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 12))
                    Text("\(category.articles.count) \(LocalizationManager.shared.t("reading.articles"))")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundColor(Color.App.textSecondary)
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.App.surface)
        .cornerRadius(20)
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Empty State View

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(Color.App.textSecondary.opacity(0.4))

            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color.App.textPrimary)

            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Color.App.textSecondary)
                .multilineTextAlignment(.center)
        }
    }
}

#Preview {
    NavigationStack {
        ReadingCategoryListView()
    }
}
