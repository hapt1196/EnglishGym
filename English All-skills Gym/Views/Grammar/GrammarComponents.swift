import SwiftUI

/// Shared step header used across all 3 Grammar exercise views.
struct GrammarStepHeader: View {
    let step: Int
    let title: String
    let subtitle: String
    let color: Color
    let index: Int
    let total: Int

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Top nav row
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color.App.textSecondary)
                        .padding(10)
                        .background(Color.App.surface)
                        .clipShape(Circle())
                }
                Spacer()
                Text("\(index + 1) / \(total)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color.App.textSecondary)
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 12)

            // Step badge + title
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizationManager.shared.t("grammar.step")) + Text(" \(step)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(color)
                        .tracking(1)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(color.opacity(0.1))
                        .cornerRadius(6)
                    Text(title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color.App.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color.App.textSecondary)
                }
                Spacer()
            }
            .padding(.horizontal, 20).padding(.bottom, 16)

            // Progress underline
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.App.neutralLight).frame(height: 4).cornerRadius(2)
                    let w = total > 0 ? geo.size.width * CGFloat(index + 1) / CGFloat(total) : 0
                    Rectangle().fill(color).frame(width: max(0, w), height: 4).cornerRadius(2)
                        .animation(.spring(response: 0.3), value: index)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 20).padding(.bottom, 4)
        }
    }
}
