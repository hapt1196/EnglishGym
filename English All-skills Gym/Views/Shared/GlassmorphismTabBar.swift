import SwiftUI

// MARK: - Glassmorphism Tab Bar
//
// "The Cognitive Sanctuary" — Bottom navigation with glassmorphism
// Features: backdrop blur (ultraThinMaterial), white/80 background,
// top outline border at 5%, rounded top corners, respects safe area

struct GlassmorphismTabBar: View {
    @Binding var selectedTab: Int

    var body: some View {
        HStack(spacing: 0) {
            tabItem(index: 0, icon: "house.fill", label: "shared.home".localized())
            tabItem(index: 1, icon: "chart.bar.xaxis", label: "shared.dashboard".localized())
            tabItem(index: 2, icon: "gearshape.fill", label: "shared.settings".localized())
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.sm)
        .background {
            ZStack {
                Rectangle()
                    .fill(Color.Surface.glass)

                Rectangle()
                    .fill(.ultraThinMaterial)

                // Top ghost border
                VStack {
                    Rectangle()
                        .fill(Color.App.outlineGhost)
                        .frame(height: 0.5)
                    Spacer()
                }
            }
        }
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: CornerRadius.xl,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: CornerRadius.xl
            )
        )
        .shadow(
            color: Color.black.opacity(0.06),
            radius: 16,
            x: 0,
            y: 4
        )
    }

    private func tabItem(index: Int, icon: String, label: String) -> some View {
        let isSelected = selectedTab == index

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(Color.App.speaking.opacity(0.12))
                            .frame(width: 52, height: 32)
                    }

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(
                            isSelected ? Color.App.speaking : Color.App.textSecondary
                        )
                }

                Text(label)
                    .font(.labelSM)
                    .foregroundColor(
                        isSelected ? Color.App.speaking : Color.App.textSecondary
                    )
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Tab Bar Height Helper

enum TabBarHeight {
    /// Total height of the glassmorphism tab bar including safe area
    static let total: CGFloat = 90
}

// MARK: - Content Padding for Tab Bar

extension View {
    /// Apply safe area padding accounting for glassmorphism tab bar
    func withTabBarPadding() -> some View {
        self.padding(.bottom, TabBarHeight.total + 20)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var selectedTab = 0

        var body: some View {
            ZStack {
                Color.Surface.base.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(0..<5) { _ in
                            RoundedRectangle(cornerRadius: 24)
                                .fill(Color.white)
                                .frame(height: 120)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top, 16)
                    .withTabBarPadding()
                }

                VStack {
                    Spacer()
                    GlassmorphismTabBar(selectedTab: $selectedTab)
                }
            }
        }
    }

    return PreviewWrapper()
}
