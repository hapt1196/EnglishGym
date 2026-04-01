import UIKit
import SwiftUI

// MARK: - Listening Haptic Feedback

enum ListeningHaptic {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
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
        guard isPlaying else { return 0.4 }
        let phase = Double(index) * 0.3
        let t = sin(date.timeIntervalSinceReferenceDate * 3.0 + phase)
        return CGFloat(0.4 + (t + 1) * 0.3)
    }
}

// MARK: - Progress Config

enum ListeningProgressConfig {
    static let totalStations = 4

    static func progressFraction(for station: ListeningStationType) -> Double {
        Double(station.rawValue) / Double(totalStations)
    }
}
