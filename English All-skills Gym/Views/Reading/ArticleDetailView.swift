import SwiftUI
import SwiftData

// MARK: - Article Detail View (Tabbed Container)

struct ArticleDetailView: View {
    let article: ReadingArticle
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var viewModel: ReadingViewModel?
    @State private var currentTab: Int = 0

    var body: some View {
        ZStack {
            Color.App.background.ignoresSafeArea()

            if let vm = viewModel {
                VStack(spacing: 0) {
                    // Custom Navigation Bar
                    CustomNavBar(
                        title: article.title,
                        onBack: { dismiss() },
                        onClose: { dismiss() }
                    )

                    // Progress Bar
                    StationProgressBar(currentStation: currentTab)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)

                    // Station Content
                    TabView(selection: $currentTab) {
                        Station1_ScanningView(viewModel: vm)
                            .tag(0)

                        Station2_SkimmingView(viewModel: vm)
                            .tag(1)

                        Station3_ReferenceView(viewModel: vm)
                            .tag(2)

                        Station4_ComprehensionView(viewModel: vm)
                            .tag(3)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .animation(.easeInOut, value: currentTab)
                }
            } else {
                ProgressView()
            }
        }
        .navigationBarHidden(true)
        .onChange(of: viewModel?.currentStation ?? 0) { _, newValue in
            currentTab = newValue
        }
        .onAppear {
            ScreenLogger.log("ArticleDetailView", details: article.title)
            let vm = ReadingViewModel(modelContext: modelContext)
            vm.loadArticle(article)
            viewModel = vm
            currentTab = 0
        }
    }
}

// MARK: - Custom Navigation Bar

struct CustomNavBar: View {
    let title: String
    let onBack: () -> Void
    let onClose: () -> Void

    var body: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .bold))
                    Text("reading.back".localized())
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(Color.App.textPrimary)
            }

            Spacer()

            Text("reading.badge".localized())
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Color.App.reading)
                .tracking(1)

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// MARK: - Station Progress Bar

struct StationProgressBar: View {
    let currentStation: Int

    private let stationNames = ["reading.scan", "reading.skim", "reading.ref", "reading.comp"].map { LocalizationManager.shared.t($0) }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<4, id: \.self) { index in
                VStack(spacing: 4) {
                    // Progress circle
                    ZStack {
                        Circle()
                            .fill(index <= currentStation ? Color.App.reading : Color.App.textSecondary.opacity(0.2))
                            .frame(width: 28, height: 28)

                        if index < currentStation {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        } else if index == currentStation {
                            Circle()
                                .fill(.white)
                                .frame(width: 10, height: 10)
                        }

                        Circle()
                            .stroke(index <= currentStation ? Color.App.reading : Color.clear, lineWidth: 2)
                            .frame(width: 28, height: 28)
                    }

                    // Label
                    Text(stationNames[index])
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(index == currentStation ? Color.App.reading : Color.App.textSecondary)
                }
                .frame(maxWidth: .infinity)

                // Connector line
                if index < 3 {
                    Rectangle()
                        .fill(index < currentStation ? Color.App.reading : Color.App.textSecondary.opacity(0.2))
                        .frame(height: 2)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 20)
                }
            }
        }
    }
}

// MARK: - Reading Complete View

struct ReadingCompleteView: View {
    let article: ReadingArticle
    let totalScore: Int
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Success icon
            ZStack {
                Circle()
                    .fill(Color.App.reading.opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundColor(Color.App.reading)
            }

            // Title
            Text("reading.complete".localized())
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color.App.textPrimary)

            // Score
            VStack(spacing: 8) {
                Text("reading.score".localized())
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.App.textSecondary)

                Text("\(totalScore)%")
                    .font(.system(size: 56, weight: .heavy))
                    .foregroundColor(scoreColor)
            }

            // Stats
            HStack(spacing: 30) {
                StatItem(value: "\(article.paragraphs.count)", label: "reading.paragraphs".localized())
                StatItem(value: "\(article.tasks.count)", label: "reading.questions".localized())
            }

            Spacer()

            // Button
            Button(action: onDismiss) {
                Text("reading.returnBtn".localized())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color.App.reading)
                    .cornerRadius(16)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color.App.background.ignoresSafeArea())
    }

    private var scoreColor: Color {
        if totalScore >= 80 { return Color.App.listening }
        if totalScore >= 60 { return Color.App.reading }
        return Color.App.grammar
    }
}

struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color.App.textPrimary)
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color.App.textSecondary)
        }
    }
}
