import SwiftUI

extension Color {
    struct App {
        static let background = Color(hex: "#F2F2F7")
        static let surface = Color.white
        static let textPrimary = Color.black
        static let textSecondary = Color(hex: "#8E8E93")
        
        // Skill Colors
        static let speaking = Color(hex: "#007AFF") // Blue
        static let listening = Color(hex: "#34C759") // Green
        static let reading = Color(hex: "#FF9500")   // Orange
        static let writing = Color(hex: "#AF52DE")   // Purple
        static let grammar = Color(hex: "#FF2D55")   // Pink
        static let vocabulary = Color(hex: "#FFCC00")// Yellow
        
        // Accents
        static let accentBlue = Color(hex: "#007AFF")
        static let accentGreen = Color(hex: "#34C759")
        static let accentRed = Color(hex: "#FF3B30")
        static let accentYellow = Color(hex: "#FFCC00")

        // Listening Station Colors
        static let listeningStation1 = Color(hex: "#EF4444")  // Red - Micro-Dictation
        static let listeningStation2 = Color(hex: "#F59E0B")  // Amber - Transcript Detective
        static let listeningStation3 = Color(hex: "#8B5CF6")   // Purple - Visual Mapping
        static let listeningStation4 = Color(hex: "#3B82F6")   // Blue - Summary Gap-Fill
        
        // Gym Vibe Neon Accents
        static let neonOrange = Color(hex: "#FF4500")
        static let neonBlue = Color(hex: "#00E5FF")
        static let neonGreen = Color(hex: "#39FF14")
        
        // Dark Theme Setup
        static let darkBackground = Color(hex: "#121212")
        static let darkSurface = Color(hex: "#1E1E1E")
        static let textLightPrimary = Color.white
        static let textLightSecondary = Color(hex: "#A0A0A5")
    }
}

// Extension to initialze Color from HEX string
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
