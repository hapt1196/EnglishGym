import SwiftUI

// MARK: - VocabNavBar

struct VocabNavBar: View {
    let title: String
    var showBackButton: Bool = false
    var onBack: (() -> Void)? = nil
    var showSettings: Bool = false
    var onSettings: (() -> Void)? = nil

    var body: some View {
        ZStack {
            // Glassmorphism: material blur over tinted background, extends into safe area
            Color.Surface.base.opacity(0.80)
            Rectangle()
                .fill(.ultraThinMaterial)

            HStack {
                if showBackButton {
                    Button(action: { onBack?() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text(title)
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(Color.App.textPrimary)
                    }
                    .buttonStyle(.plain)
                } else {
                    HStack(spacing: Spacing.sm) {
                        // Avatar circle
                        Circle()
                            .fill(Color.Surface.containerHigh)
                            .frame(width: 40, height: 40)
                            .overlay {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color.App.textSecondary)
                            }

                        Text(title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color.App.textPrimary)
                    }
                }

                Spacer()

                if showSettings {
                    Button(action: { onSettings?() }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
        .frame(height: 56)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.App.outlineVariant)
                .frame(height: 0.5)
        }
    }
}

// MARK: - VocabStepProgress

struct VocabStepProgress: View {
    let currentStep: Int
    let totalSteps: Int
    let stepName: String

    private var progress: CGFloat {
        guard totalSteps > 0 else { return 0 }
        return CGFloat(currentStep - 1) / CGFloat(totalSteps)
    }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            HStack {
                Text(String(format: "vocab.stepOf".localized(), currentStep, totalSteps))
                    .font(.labelMD)
                    .foregroundColor(Color.App.vocabulary)
                    .textCase(.uppercase)
                Spacer()
                Text(stepName)
                    .font(.labelMD)
                    .foregroundColor(Color.App.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.Surface.containerHigh)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.App.vocabulary)
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: progress)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, Spacing.lg)
    }
}

// MARK: - VocabPrimaryButton

struct VocabPrimaryButton: View {
    let title: String
    var icon: String? = nil
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
                Text(title)
                    .font(.labelLG)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.lg - 4)
            .background(Color.App.vocabulary)
            .cornerRadius(CornerRadius.xl)
            .shadow(
                color: AppShadow.floating.color,
                radius: AppShadow.floating.radius,
                x: AppShadow.floating.x,
                y: AppShadow.floating.y
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - VocabSecondaryButton

struct VocabSecondaryButton: View {
    let title: String
    let icon: String
    var isEnabled: Bool = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                Text(title)
                    .font(.labelLG)
            }
            .foregroundColor(Color.App.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.lg - 4)
            .background(Color.Surface.containerHigh)
            .cornerRadius(CornerRadius.xl)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}

// MARK: - VocabStatBadge

struct VocabStatBadge: View {
    let label: String
    let value: String
    var style: Style = .normal

    enum Style { case root, normal }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(label)
                .font(.labelSM)
                .foregroundColor(Color.App.textSecondary)
                .textCase(.uppercase)

            Text(value)
                .font(.bodyMD)
                .fontWeight(.semibold)
                .italic(style == .root)
                .foregroundColor(Color.App.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.sm)
        .background(Color.Surface.containerLow)
        .cornerRadius(CornerRadius.lg)
    }
}

// MARK: - VocabGlassInput

struct VocabGlassInput: View {
    @Binding var text: String
    let placeholder: String
    var isFocused: FocusState<Bool>.Binding  // no @Bindable — Binding<Bool> is not @Observable
    var hintAction: (() -> Void)? = nil

    var body: some View {
        ZStack(alignment: .trailing) {
            TextField("", text: $text)
                .font(.titleLG)
                .foregroundColor(Color.App.textPrimary)
                .padding(Spacing.lg)
                .padding(.trailing, hintAction != nil ? 56 : Spacing.lg)
                .background(Color.Surface.card)
                .cornerRadius(CornerRadius.xl)
                .overlay(alignment: .center) {
                    if isFocused.wrappedValue {
                        RoundedRectangle(cornerRadius: CornerRadius.xl)
                            .stroke(Color.App.vocabulary.opacity(0.10), lineWidth: 4)
                    }
                }
                .overlay(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.titleLG)
                            .foregroundColor(Color.App.textSecondary.opacity(0.5))
                            .padding(.leading, Spacing.lg + 4)
                            .allowsHitTesting(false)
                    }
                }

            if hintAction != nil {
                Button(action: { hintAction?() }) {
                    ZStack {
                        Circle()
                            .fill(Color.Surface.containerLow)
                            .frame(width: 40, height: 40)

                        Image(systemName: "lightbulb")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color.App.textSecondary)
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.trailing, Spacing.sm)
            }
        }
    }
}

// MARK: - VocabTabBar

struct VocabTabBar: View {
    let activeTab: Tab
    let onTabSelect: (Tab) -> Void

    enum Tab: String, CaseIterable {
        case learn = "vocab.learn"
        case review = "vocab.review"
        case stats = "vocab.stats"
        case profile = "vocab.profile"

        var icon: String {
            switch self {
            case .learn:   return "book.fill"
            case .review:  return "text.alignleft"
            case .stats:   return "chart.bar.fill"
            case .profile: return "person.fill"
            }
        }

        var filledIcon: String {
            switch self {
            case .learn:   return "book.fill"
            case .review:  return "text.alignleft"
            case .stats:   return "chart.bar.fill"
            case .profile: return "person.fill"
            }
        }
    }

    var body: some View {
        ZStack {
            // Glassmorphism background
            Color.Surface.base.opacity(0.80)
            Rectangle()
                .fill(.ultraThinMaterial)

            HStack(spacing: 0) {
                ForEach(VocabTabBar.Tab.allCases, id: \.self) { tab in
                    tabButton(for: tab)
                }
            }
        }
        .frame(height: 80)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.App.outlineVariant)
                .frame(height: 0.5)
        }
    }

    private func tabButton(for tab: VocabTabBar.Tab) -> some View {
        let isActive = activeTab == tab
        return Button {
            onTabSelect(tab)
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isActive {
                        RoundedRectangle(cornerRadius: CornerRadius.md)
                            .fill(Color.App.speaking.opacity(0.10))
                    }
                    Image(systemName: isActive ? tab.filledIcon : tab.icon)
                        .font(.system(size: 20, weight: isActive ? .bold : .semibold))
                        .foregroundColor(isActive ? Color.App.speaking : Color.App.textSecondary)
                }
                .frame(width: isActive ? 52 : 28, height: 32)

                Text(tab.rawValue.localized())
                    .font(.labelSM)
                    .foregroundColor(isActive ? Color.App.speaking : Color.App.textSecondary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
