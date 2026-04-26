import SwiftUI
import SwiftData

struct RealSettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: SettingsViewModel?

    var body: some View {
        ZStack {
            Color.Surface.base.ignoresSafeArea()

            if let vm = viewModel {
                ScrollView {
                    VStack(spacing: Spacing.lg) {
                        // Header
                        Text("settings.title")
                            .localized("settings.title")
                            .font(.displayMD)
                            .foregroundColor(Color.App.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.top, Spacing.xxl)

                        // Section 1: Language
                        SettingsSectionView(titleKey: "settings.language") {
                            Picker("", selection: Binding(
                                get: { vm.selectedLanguage },
                                set: { vm.selectedLanguage = $0 }
                            )) {
                            Text("settings.language.en")
                                .localized("settings.language.en")
                                .tag("en")
                            Text("settings.language.vi")
                                .localized("settings.language.vi")
                                .tag("vi")
                            }
                            .pickerStyle(.segmented)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                        }

                        // Section 2: Reminders
                        SettingsSectionView(titleKey: "settings.reminders") {
                            VStack(spacing: 0) {
                                // Toggle row
                                HStack {
                                    Text("settings.reminders.toggle")
                                        .localized("settings.reminders.toggle")
                                        .font(.bodyMD)
                                        .foregroundColor(Color.App.textPrimary)

                                    Spacer()

                                    Toggle("", isOn: Binding(
                                        get: { vm.reminderEnabled },
                                        set: { vm.reminderEnabled = $0 }
                                    ))
                                    .labelsHidden()
                                    .tint(Color.App.speaking)
                                }
                                .padding(.horizontal, Spacing.md)
                                .padding(.vertical, Spacing.md)

                                // Time picker (chỉ hiện khi enabled)
                                if vm.reminderEnabled {
                                    Divider()
                                        .padding(.horizontal, Spacing.md)

                                    HStack {
                                        Text("settings.reminders.time")
                                            .localized("settings.reminders.time")
                                            .font(.bodyMD)
                                            .foregroundColor(Color.App.textPrimary)

                                        Spacer()

                                        DatePicker(
                                            "",
                                            selection: Binding(
                                                get: { vm.reminderTime },
                                                set: { vm.reminderTime = $0 }
                                            ),
                                            displayedComponents: .hourAndMinute
                                        )
                                        .labelsHidden()
                                        .tint(Color.App.speaking)
                                    }
                                    .padding(.horizontal, Spacing.md)
                                    .padding(.vertical, Spacing.md)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                                }
                            }
                        }

                        Spacer(minLength: Spacing.xxl)
                    }
                    .padding(.horizontal, Spacing.md)
                }
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = SettingsViewModel(modelContext: modelContext)
            }
            ScreenLogger.log("SettingsView")
        }
    }
}

// MARK: - Settings Section Card

/// Wrapper card cho mỗi section trong Settings.
struct SettingsSectionView<Content: View>: View {
    let titleKey: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(titleKey)
                .localized(titleKey)
                .font(.titleSM)
                .foregroundColor(Color.App.textSecondary)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.md)

            VStack(spacing: 0) {
                content()
            }
            .background(Color.Surface.card)
            .clipShape(RoundedRectangle(cornerRadius: CornerRadius.md))
            .cardStyle()
        }
    }
}
