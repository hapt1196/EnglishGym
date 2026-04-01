import SwiftUI

// MARK: - Confetti View (Shared — dùng chung cho Writing & Listening)

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let color: Color
    let size: CGFloat
    let offsetY: CGFloat
    let rotation: Double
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

// MARK: - Confetti Modifier

struct ConfettiModifier: ViewModifier {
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

extension View {
    func confetti(trigger: Bool) -> some View {
        modifier(ConfettiModifier(trigger: trigger))
    }
}
