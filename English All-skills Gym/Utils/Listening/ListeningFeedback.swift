import UIKit
import SwiftUI

// MARK: - Listening Feedback Messages

enum ListeningFeedbackMessage {
    // Station 1
    static let dictationCorrect = "Perfect! You nailed every word. 🎉"
    static let dictationError = "Not quite right. Check your spelling and try again."
    static let dictationHint = "Check the Vietnamese translation below for guidance."

    // Station 2
    static func transcriptError(found: Int, total: Int) -> String {
        "Found \(found)/\(total) wrong words. Keep listening carefully!"
    }
    static let transcriptCorrect = "Excellent detective work! ✨"

    // Station 3
    static let visualCorrect = "All labels placed correctly! 🗺️"
    static func visualError(correct: Int, total: Int) -> String {
        "\(correct)/\(total) zones correct. Try again!"
    }

    // Station 4
    static let gapFillCorrect = "All gaps filled correctly! 🌟"
    static func gapFillError(correct: Int, total: Int) -> String {
        "\(correct)/\(total) gaps correct."
    }

    // Generic
    static let tryAgain = "Try again!"
    static let noInput = "Please enter your answer."
}

// MARK: - Listening Haptic Feedback

enum ListeningHaptic {
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }

    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
}

// MARK: - Audio Waveform View

struct ListeningAudioWaveformView: View {
    let isPlaying: Bool
    let color: Color

    private let barCount = 30

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.08)) { timeline in
            HStack(spacing: 3) {
                ForEach(0..<barCount, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color.opacity(0.6))
                        .frame(width: 4)
                        .scaleEffect(y: barScale(at: index, date: timeline.date), anchor: .center)
                }
            }
        }
        .frame(height: 36)
    }

    private func barScale(at index: Int, date: Date) -> CGFloat {
        if !isPlaying {
            return 0.4
        }
        let phase = Double(index) * 0.3
        let t = sin(date.timeIntervalSinceReferenceDate * 3.0 + phase)
        return CGFloat(0.4 + (t + 1) * 0.3)
    }
}

// MARK: - Listening Progress Config

enum ListeningProgressConfig {
    static let totalStations = 4

    static func progressFraction(for station: ListeningStationType) -> Double {
        Double(station.rawValue) / Double(totalStations)
    }
}
