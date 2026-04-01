import SwiftUI

// MARK: - Skill Helpers
//
// Trả về SF Symbol icon và Color tương ứng với tên kỹ năng.

/// Trả về SF Symbol icon tương ứng với tên kỹ năng.
func skillIcon(for name: String) -> String {
    switch name {
    case "Speaking":   return "mic.fill"
    case "Listening":  return "headphones"
    case "Reading":    return "book.fill"
    case "Writing":    return "pencil"
    case "Grammar":    return "puzzlepiece.fill"
    case "Vocabulary": return "star.fill"
    default:           return "books.vertical.fill"
    }
}

/// Trả về Color tương ứng với tên kỹ năng.
func skillColor(for name: String) -> Color {
    switch name {
    case "Speaking":   return Color.App.speaking
    case "Listening":  return Color.App.listening
    case "Reading":   return Color.App.reading
    case "Writing":   return Color.App.writing
    case "Grammar":   return Color.App.grammar
    case "Vocabulary":return Color.App.vocabulary
    default:          return Color.App.textSecondary
    }
}
