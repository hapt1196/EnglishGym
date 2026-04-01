import SwiftUI

// MARK: - View Extension: Placeholder
//
// REASON: `placeholder` modifier được copy trong nhiều file.
// Giờ tập trung tại đây để tuân thủ DRY.

extension View {
    /// Hiển thị placeholder text bên trong TextField khi trường trống.
    /// - Parameters:
    ///   - shouldShow: Hiện placeholder khi `true`.
    ///   - alignment: Căn chỉnh placeholder.
    ///   - placeholder: View placeholder content.
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .center,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}
