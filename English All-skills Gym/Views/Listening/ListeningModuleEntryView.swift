import SwiftUI

// MARK: - Listening Module Entry View

struct ListeningModuleEntryView: View {
    @State private var categories: [ListeningCategory] = []
    @State private var isLoading = true

    private let seedingService = ListeningDataSeedingService.shared

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if isLoading {
                ProgressView()
                    .scaleEffect(1.2)
            } else if categories.isEmpty {
                emptyState
            } else {
                content
            }
        }
        .navigationTitle("listening.title").localized()
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            ScreenLogger.log("ListeningModuleEntryView")
            loadCategories()
        }
    }

    // MARK: - Content

    private var content: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                headerSection

                ForEach(categories) { category in
                    NavigationLink(destination: ListeningCategoryListView(listeningCategory: category)) {
                        ListeningCategoryCard(category: category)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "headphones")
                    .font(.system(size: 16, weight: .bold))
                Text("listening.drill").localized()
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(Color.App.listening)
            .padding(.horizontal, 12).padding(.vertical, 6)
            .background(Color.App.listening.opacity(0.1))
            .cornerRadius(20)

            Text("listening.desc").localized()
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
            Image(systemName: "headphones")
                .font(.system(size: 48))
                .foregroundColor(Color.App.listening.opacity(0.4))

            Text("listening.empty").localized()
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color.App.textSecondary)

            Text("listening.checkLater").localized()
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color.App.textSecondary.opacity(0.7))
        }
    }

    // MARK: - Load Data

    private func loadCategories() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let loaded = seedingService.loadCategories()
            DispatchQueue.main.async {
                self.categories = loaded
                self.isLoading = false
            }
        }
    }
}

// MARK: - Listening Category Card

private struct ListeningCategoryCard: View {
    let category: ListeningCategory

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.App.listening.opacity(0.12))
                    .frame(width: 56, height: 56)

                Image(systemName: "waveform")
                    .font(.system(size: 24))
                    .foregroundColor(Color.App.listening)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(category.title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color.App.textPrimary)

                Text("\(category.topics.count) topic(s)")
                    .font(.system(size: 14, weight: .medium))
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
