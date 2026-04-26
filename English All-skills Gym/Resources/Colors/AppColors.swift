import SwiftUI

// MARK: - Design System: English Gym Pro
//
// "The Cognitive Sanctuary" — Premium editorial experience
// Inspired by: newdesign21032026/lingogym_pro/DESIGN.md
// Font: SF Pro / San Francisco (iOS native, no Inter)
// Rule: NO 1px solid borders for sectioning. Use tonal surface shifts instead.

// MARK: - Color Extension (HEX support)

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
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

// MARK: - Surface Hierarchy (4-level tonal system)
//
// Level 0: Base background — page root
// Level 1: Section background — groups of related content
// Level 2: Interactive card — tappable surfaces
// Floating: Glassmorphism — nav bars, modals, overlays

extension Color {
    struct Surface {
        /// Base page background (Level 0) — adapts to light/dark mode
        static let base = Color(uiColor: .systemBackground)

        /// Section background (Level 1) — groups of related content
        static let containerLow = Color(uiColor: .secondarySystemBackground)

        /// Interactive card surface (Level 2) — tappable elements
        static let card = Color(uiColor: .secondarySystemGroupedBackground)

        /// Highest surface for nested cards
        static let containerHigh = Color(uiColor: .tertiarySystemBackground)

        /// Floating glass surface — use with .ultraThinMaterial
        static let glass = Color(uiColor: .systemBackground).opacity(0.80)
    }
}

// MARK: - App Colors (Backward-compatible + new tokens)

extension Color {
    struct App {
        // MARK: Text Colors — adapts to light/dark mode
        /// Primary text
        static let textPrimary = Color(uiColor: .label)
        /// Secondary/muted text
        static let textSecondary = Color(uiColor: .secondaryLabel)
        /// Tertiary text — very subtle
        static let textTertiary = Color(uiColor: .tertiaryLabel)

        // MARK: Surface Colors (Backward compatible)
        static let background = Color.Surface.base
        static let surface = Color.Surface.card

        // MARK: Skill Colors (Updated per design spec)
        /// Speaking — Primary Blue (slightly darker for premium feel)
        static let speaking = Color(hex: "#0058bc")
        /// Listening — Secondary Green
        static let listening = Color(hex: "#006e28")
        /// Reading — Tertiary Brown (editorial feel, not orange)
        static let reading = Color(hex: "#894d00")
        /// Writing — System Purple
        static let writing = Color(hex: "#AF52DE")
        /// Grammar — Error Red (authoritative accent)
        static let grammar = Color(hex: "#ba1a1a")
        /// Vocabulary — Accent Yellow
        static let vocabulary = Color(hex: "#FFCC00")

        // MARK: Skill Colors (Container/10% opacity variants)
        /// Use these as background fills on skill cards
        static let speakingContainer = Color(hex: "#0058bc").opacity(0.10)
        static let listeningContainer = Color(hex: "#006e28").opacity(0.10)
        static let readingContainer = Color(hex: "#894d00").opacity(0.10)
        static let writingContainer = Color(hex: "#AF52DE").opacity(0.10)
        static let grammarContainer = Color(hex: "#ba1a1a").opacity(0.10)
        static let vocabularyContainer = Color(hex: "#FFCC00").opacity(0.10)

        // MARK: Progress Track Colors
        /// Progress track background (neutral light)
        static let trackLight = Color(hex: "#e5e5ea")
        static let trackMedium = Color(hex: "#c7c7cc")

        // MARK: Accent Colors
        static let accentBlue = Color(hex: "#0070eb")   // Lighter hover state
        static let accentGreen = Color(hex: "#34c759")
        static let accentRed = Color(hex: "#ff3b30")
        static let accentYellow = Color(hex: "#ffcc00")
        static let accentOrange = Color(hex: "#ff9500")

        // MARK: Listening Station Colors
        static let listeningStation1 = Color(hex: "#ef4444")  // Red
        static let listeningStation2 = Color(hex: "#f59e0b")  // Amber
        static let listeningStation3 = Color(hex: "#8b5cf6")  // Purple
        static let listeningStation4 = Color(hex: "#3b82f6")  // Blue

        // MARK: Semantic Feedback Colors
        /// Success — use for passed stages, correct answers
        static let success = Color(hex: "#006e28")
        /// Warning — use for needs improvement
        static let warning = Color(hex: "#f59e0b")
        /// Error — use for failed stages, wrong answers
        static let error = Color(hex: "#ba1a1a")
        /// Info — informational hints
        static let info = Color(hex: "#ff9500")

        // MARK: Divider / Outline (Ghost Border — adapts to mode)
        /// Use for subtle outlines, NOT 1px solid dividers
        static let outlineGhost = Color(uiColor: .separator)
        static let outlineVariant = Color(uiColor: .separator)

        // MARK: Dark Theme (defined but not active)
        static let darkBackground = Color(hex: "#121212")
        static let darkSurface = Color(hex: "#1e1e1e")
        static let textLightPrimary = Color.white
        static let textLightSecondary = Color(hex: "#a0a0a5")

        // MARK: Legacy Accent Colors (kept for backward compat)
        static let writingAmber = Color(hex: "#F59E0B")
        static let writingOrange = Color(hex: "#F97316")
        static let writingBlue = Color(hex: "#3B82F6")
        static let neonOrange = Color(hex: "#FF4500")
        static let neonBlue = Color(hex: "#00E5FF")
        static let neonGreen = Color(hex: "#39FF14")

        // MARK: Neutral Grays
        static let neutralLight = Color(hex: "#E5E5EA")
        static let neutralMid = Color(hex: "#C7C7CC")

        // MARK: - Flashcard State Colors
        /// Word status colors matching design spec stacked bar
        /// New: neutral gray
        static let flashcardNew = Color(hex: "#e2e2e7")       // surface-variant
        /// Learning: vocabulary yellow
        static let flashcardLearning = Color(hex: "#FFCC00")   // vocabulary
        /// Young: speaking blue
        static let flashcardYoung = Color(hex: "#0058bc")      // speaking
        /// Mature: listening green
        static let flashcardMature = Color(hex: "#006e28")    // listening
        /// Mastered: system purple
        static let flashcardMastered = Color(hex: "#AF52DE")    // writing
    }
}

// MARK: - Typography System (SF Pro / San Francisco)
//
// Semantic type scale — use these tokens instead of raw .font(.system(...))
// Design: iOS 18 native, no Inter

extension Font {
    /// Display Large — success states, milestones, celebration
    /// Size: 34pt, Weight: 800 (Extrabold)
    static let displayLG = Font.system(size: 34, weight: .black, design: .default)

    /// Display Medium — screen-level hero text
    /// Size: 28pt, Weight: 700 (Bold)
    static let displayMD = Font.system(size: 28, weight: .bold, design: .default)

    /// Headline Large — main screen titles, page anchors
    /// Size: 2rem (32pt), Weight: 700 (Bold)
    static let headlineLG = Font.system(size: 32, weight: .bold, design: .default)

    /// Headline Medium — section headers
    /// Size: 24pt, Weight: 700 (Bold)
    static let headlineMD = Font.system(size: 24, weight: .bold, design: .default)

    /// Title Large — card headers, prominent labels
    /// Size: 22pt, Weight: 600 (Semibold)
    static let titleLG = Font.system(size: 22, weight: .semibold, design: .default)

    /// Title Medium — sub-card headers
    /// Size: 18pt, Weight: 600 (Semibold)
    static let titleMD = Font.system(size: 18, weight: .semibold, design: .default)

    /// Title Small — compact labels
    /// Size: 16pt, Weight: 600 (Semibold)
    static let titleSM = Font.system(size: 16, weight: .semibold, design: .default)

    /// Body Large — main content text
    /// Size: 17pt, Weight: .regular, Line Height: 1.5× (SF Pro default)
    static let bodyLG = Font.system(size: 17, weight: .regular, design: .default)

    /// Body Medium — secondary content
    /// Size: 15pt, Weight: .regular
    static let bodyMD = Font.system(size: 15, weight: .regular, design: .default)

    /// Body Small — tertiary content
    /// Size: 13pt, Weight: .regular
    static let bodySM = Font.system(size: 13, weight: .regular, design: .default)

    /// Label Large — button text, prominent labels
    /// Size: 16pt, Weight: 600 (Semibold)
    static let labelLG = Font.system(size: 16, weight: .semibold, design: .default)

    /// Label Medium — tags, badges, metadata
    /// Size: 12pt, Weight: 500 (Medium), always uppercase or medium weight
    static let labelMD = Font.system(size: 12, weight: .medium, design: .default)

    /// Label Small — tiny metadata
    /// Size: 11pt, Weight: 500 (Medium)
    static let labelSM = Font.system(size: 11, weight: .medium, design: .default)

    /// Karaoke — speaking practice syllable display
    /// Size: 36pt, Weight: 700 (Bold)
    static let karaoke = Font.system(size: 36, weight: .bold, design: .default)

    /// Karaoke IPA — phonetic transcription
    /// Size: 18pt, Design: Monospaced
    static let karaokeIPA = Font.system(size: 18, weight: .regular, design: .monospaced)

    /// Score — large score/percentage display
    /// Size: 56pt, Weight: 800 (Black)
    static let score = Font.system(size: 56, weight: .black, design: .default)

    /// Mono — monospaced content (timers, counters)
    /// Size: 16pt, Design: Monospaced
    static let mono = Font.system(size: 16, weight: .medium, design: .monospaced)

    /// Mono Large — timer display
    /// Size: 48pt, Design: Monospaced
    static let monoLG = Font.system(size: 48, weight: .bold, design: .monospaced)
}

// MARK: - Spacing System (8pt Grid)
//
// Consistent spacing based on 8pt grid for vertical rhythm

enum Spacing {
    /// 4pt — tight spacing within components
    static let xxs: CGFloat = 4
    /// 8pt — default intra-component spacing
    static let xs: CGFloat = 8
    /// 12pt — small gaps
    static let sm: CGFloat = 12
    /// 16pt — standard padding
    static let md: CGFloat = 16
    /// 20pt — card internal padding
    static let lg: CGFloat = 20
    /// 24pt — section spacing
    static let xl: CGFloat = 24
    /// 32pt — large section gaps
    static let xxl: CGFloat = 32
    /// 40pt — screen-level spacing
    static let xxxl: CGFloat = 40
}

// MARK: - Corner Radius System

enum CornerRadius {
    /// Small — chips, small badges
    static let sm: CGFloat = 8
    /// Medium — small cards, buttons
    static let md: CGFloat = 12
    /// Large — cards, modals
    static let lg: CGFloat = 16
    /// XLarge — primary cards (24px for iOS 18 aesthetic)
    static let xl: CGFloat = 24
    /// Full — circular elements
    static let full: CGFloat = 999
}

// MARK: - Shadow Presets

struct AppShadow {
    /// Card shadow — adapts to dark mode (higher opacity on dark backgrounds)
    static let card = (color: Color.black.opacity(0.10), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(8))

    /// Small card shadow — compact elements
    static let small = (color: Color.black.opacity(0.08), radius: CGFloat(8), x: CGFloat(0), y: CGFloat(4))

    /// Floating shadow — active CTAs, FAB buttons
    static let floating = (color: Color.black.opacity(0.15), radius: CGFloat(32), x: CGFloat(0), y: CGFloat(12))

    /// Skill icon shadow — colored icon badges
    static func skillIcon(color: Color) -> (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
        (color.opacity(0.30), 8, 0, 4)
    }

    /// Primary button shadow
    static let primaryButton = (color: Color.App.speaking.opacity(0.30), radius: CGFloat(12), x: CGFloat(0), y: CGFloat(6))
}

// MARK: - Card Style Modifier

struct CardStyle: ViewModifier {
    let radius: CGFloat
    let padding: CGFloat
    let shadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat)

    init(
        radius: CGFloat = CornerRadius.xl,
        padding: CGFloat = Spacing.lg,
        shadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) = AppShadow.card
    ) {
        self.radius = radius
        self.padding = padding
        self.shadow = shadow
    }

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.App.surface)
            .cornerRadius(radius)
            .shadow(
                color: shadow.color,
                radius: shadow.radius,
                x: shadow.x,
                y: shadow.y
            )
    }
}

extension View {
    /// Apply card style with configurable radius, padding, and shadow
    func cardStyle(
        radius: CGFloat = CornerRadius.xl,
        padding: CGFloat = Spacing.lg,
        shadow: (color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) = AppShadow.card
    ) -> some View {
        modifier(CardStyle(radius: radius, padding: padding, shadow: shadow))
    }

    /// Apply section card style (containerLow background, no shadow)
    func sectionCard() -> some View {
        modifier(CardStyle(radius: CornerRadius.xl, padding: Spacing.lg, shadow: AppShadow.small))
    }
}

// MARK: - Skill Color Helper

extension Color.App {
    /// Returns the correct skill color from a SkillType name string
    static func skillColor(for name: String) -> Color {
        switch name.lowercased() {
        case "speaking": return speaking
        case "listening": return listening
        case "reading": return reading
        case "writing": return writing
        case "grammar": return grammar
        case "vocabulary": return vocabulary
        default: return textSecondary
        }
    }

    /// Returns the container (10% opacity) variant for a skill color
    static func skillContainer(for name: String) -> Color {
        switch name.lowercased() {
        case "speaking": return speakingContainer
        case "listening": return listeningContainer
        case "reading": return readingContainer
        case "writing": return writingContainer
        case "grammar": return grammarContainer
        case "vocabulary": return vocabularyContainer
        default: return Color.Surface.containerLow
        }
    }
}
