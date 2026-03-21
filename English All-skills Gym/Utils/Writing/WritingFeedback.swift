import Foundation

// MARK: - Writing Feedback Messages

enum WritingFeedbackMessage {
    // MARK: - Translation Station

    static func translationError(
        missingKeywords: [String],
        hasWrongStructure: Bool = false
    ) -> String {
        if !missingKeywords.isEmpty {
            let keywordList = missingKeywords.map { "[\($0)]" }.joined(separator: ", ")
            return "Missing required keyword(s): \(keywordList)"
        }
        if hasWrongStructure {
            return "The sentence structure needs adjustment. Try again!"
        }
        return "Not quite right. Check the grammar and try again."
    }

    static let translationCorrect = "Perfect! ✅"

    // MARK: - Expansion Station

    static func expansionError(missingKeywords: [String]) -> String {
        if !missingKeywords.isEmpty {
            let keywordList = missingKeywords.map { "[\($0)]" }.joined(separator: ", ")
            return "Remember to include: \(keywordList)"
        }
        return "Keep expanding! Add more detail to the sentence."
    }

    static let expansionCorrect = "Great expansion! 🌟"

    // MARK: - Paraphrasing Station

    static func paraphrasingError(missingKeywords: [String] = []) -> String {
        if !missingKeywords.isEmpty {
            return "Try a different paraphrase. Check the keyword usage."
        }
        return "That's not quite a good paraphrase. Try rewriting with different structure."
    }

    static let paraphrasingCorrect = "Well paraphrased! ✨"

    // MARK: - Block Building Station

    static func blockBuildingError(emptyBlocks: [Int]) -> String {
        if emptyBlocks.isEmpty {
            return "Each paragraph needs at least 5 words."
        }
        let blockNames = ["Topic Sentence", "Explanation", "Example"]
        let emptyBlockNames = emptyBlocks.compactMap { index -> String? in
            guard index < blockNames.count else { return nil }
            return blockNames[index]
        }
        return "Please fill in: \(emptyBlockNames.joined(separator: ", "))"
    }

    static let blockBuildingCorrect = "Excellent paragraph structure! 📝"

    // MARK: - Generic

    static let tryAgain = "Try again!"
    static let noInput = "Please enter your answer."
}

// MARK: - Haptic Feedback Helper

import UIKit

enum WritingHaptic {
    /// Light tap for UI interactions
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    /// Medium tap for station transitions
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    /// Error feedback (strong, distinct pattern)
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }

    /// Success feedback
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    /// Warning feedback
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
}

// MARK: - Confetti Animation (Lightweight, no external deps)

import SwiftUI

struct ConfettiModifier: ViewModifier {
    @State private var isAnimating = false
    let trigger: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if trigger {
                    ConfettiView()
                        .allowsHitTesting(false)
                }
            }
    }
}

struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isAnimating = false

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: particle.size, height: particle.size)
                        .position(particle.position)
                        .opacity(isAnimating ? 0 : 1)
                        .offset(y: isAnimating ? particle.offsetY : 0)
                        .rotationEffect(.degrees(isAnimating ? particle.rotation : 0))
                }
            }
            .onAppear {
                generateParticles(in: geometry.size)
                withAnimation(.easeOut(duration: 1.5)) {
                    isAnimating = true
                }
            }
        }
    }

    private func generateParticles(in size: CGSize) {
        let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]
        let centerX = size.width / 2
        let centerY = size.height / 2

        particles = (0..<30).map { _ in
            ConfettiParticle(
                position: CGPoint(x: centerX, y: centerY),
                color: colors.randomElement()!,
                size: CGFloat.random(in: 4...10),
                offsetY: CGFloat.random(in: 100...300),
                rotation: Double.random(in: 180...720)
            )
        }
    }
}

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let color: Color
    let size: CGFloat
    let offsetY: CGFloat
    let rotation: Double
}

extension View {
    func confetti(trigger: Bool) -> some View {
        modifier(ConfettiModifier(trigger: trigger))
    }
}

// MARK: - Progress Bar Constants

enum WritingProgressConfig {
    static let totalStations = 4

    static func progressFraction(for station: WritingStationType) -> Double {
        Double(station.rawValue) / Double(totalStations)
    }

    static func progressFraction(for index: Int) -> Double {
        Double(index + 1) / Double(totalStations)
    }
}
