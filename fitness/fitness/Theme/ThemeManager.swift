import SwiftUI
import UIKit

enum AppTheme: String, CaseIterable, Identifiable {
    case midnight
    case ember
    case ocean
    case forest
    case lavender
    case light

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .midnight: return "Midnight"
        case .ember: return "Ember"
        case .ocean: return "Ocean"
        case .forest: return "Forest"
        case .lavender: return "Lavender"
        case .light: return "Light"
        }
    }

    var accent: Color {
        switch self {
        case .midnight: return Color(red: 0.45, green: 0.55, blue: 1.0)
        case .ember: return Color(red: 1.0, green: 0.45, blue: 0.25)
        case .ocean: return Color(red: 0.15, green: 0.75, blue: 0.85)
        case .forest: return Color(red: 0.2, green: 0.84, blue: 0.56)
        case .lavender: return Color(red: 0.7, green: 0.5, blue: 1.0)
        case .light: return Color(red: 0.2, green: 0.5, blue: 1.0)
        }
    }

    var isDark: Bool {
        self != .light
    }

    var gradientColors: [Color] {
        switch self {
        case .midnight:
            return [
                Color(red: 0.06, green: 0.06, blue: 0.18),
                Color(red: 0.12, green: 0.08, blue: 0.28),
                Color(red: 0.04, green: 0.04, blue: 0.12),
            ]
        case .ember:
            return [
                Color(red: 0.22, green: 0.06, blue: 0.02),
                Color(red: 0.32, green: 0.1, blue: 0.04),
                Color(red: 0.16, green: 0.04, blue: 0.01),
            ]
        case .ocean:
            return [
                Color(red: 0.02, green: 0.12, blue: 0.22),
                Color(red: 0.04, green: 0.18, blue: 0.32),
                Color(red: 0.01, green: 0.08, blue: 0.18),
            ]
        case .forest:
            return [
                Color(red: 0.02, green: 0.16, blue: 0.08),
                Color(red: 0.04, green: 0.22, blue: 0.12),
                Color(red: 0.01, green: 0.12, blue: 0.06),
            ]
        case .lavender:
            return [
                Color(red: 0.16, green: 0.06, blue: 0.26),
                Color(red: 0.22, green: 0.08, blue: 0.36),
                Color(red: 0.1, green: 0.04, blue: 0.2),
            ]
        case .light:
            return [
                Color(red: 0.95, green: 0.96, blue: 0.98),
                Color(red: 0.92, green: 0.94, blue: 0.97),
                Color(red: 0.96, green: 0.97, blue: 0.99),
            ]
        }
    }

    var cardBackground: Color {
        switch self {
        case .light:
            return Color.white.opacity(0.8)
        case .ember:
            return Color(red: 1.0, green: 0.6, blue: 0.4).opacity(0.1)
        case .ocean:
            return Color(red: 0.2, green: 0.7, blue: 0.9).opacity(0.1)
        case .forest:
            return Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.1)
        case .lavender:
            return Color(red: 0.7, green: 0.5, blue: 1.0).opacity(0.1)
        case .midnight:
            return Color(red: 0.4, green: 0.4, blue: 1.0).opacity(0.08)
        }
    }

    var cardBorder: Color {
        switch self {
        case .light:
            return Color.black.opacity(0.06)
        default:
            return Color.white.opacity(0.1)
        }
    }

    var tertiaryFill: Color {
        switch self {
        case .light:
            return Color.black.opacity(0.05)
        case .ember:
            return Color(red: 1.0, green: 0.5, blue: 0.3).opacity(0.12)
        case .ocean:
            return Color(red: 0.2, green: 0.7, blue: 0.9).opacity(0.12)
        case .forest:
            return Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.12)
        case .lavender:
            return Color(red: 0.7, green: 0.5, blue: 1.0).opacity(0.12)
        case .midnight:
            return Color(red: 0.4, green: 0.4, blue: 1.0).opacity(0.1)
        }
    }

    var previewGradient: LinearGradient {
        LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

@Observable
final class ThemeManager {
    static let shared = ThemeManager()

    var currentTheme: AppTheme = .midnight

    // Keep for backward compat with existing AccentColorOption references
    var accentColor: AccentColorOption {
        get {
            switch currentTheme {
            case .forest: return .green
            case .ocean: return .blue
            case .ember: return .orange
            default: return .green
            }
        }
        set {
            // Legacy setter — map old accent to closest theme
            switch newValue {
            case .green: currentTheme = .forest
            case .blue: currentTheme = .ocean
            case .orange: currentTheme = .ember
            }
        }
    }

    var isDarkMode: Bool {
        currentTheme.isDark
    }

    var currentAccent: Color {
        currentTheme.accent
    }

    var backgroundColor: Color {
        currentTheme.gradientColors[0]
    }

    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: currentTheme.gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var cardBackground: Color {
        currentTheme.cardBackground
    }

    var cardBorder: Color {
        currentTheme.cardBorder
    }

    var tertiaryFill: Color {
        currentTheme.tertiaryFill
    }

    func apply(theme: AppTheme) {
        currentTheme = theme
    }

    func apply(accent: AccentColorOption) {
        accentColor = accent
    }

    func toggleDarkMode() {
        if currentTheme == .light {
            currentTheme = .midnight
        } else {
            currentTheme = .light
        }
    }
}

// MARK: - Theme Background Modifier

struct ThemeBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                ThemeManager.shared.backgroundGradient
                    .ignoresSafeArea()
            }
    }
}

extension View {
    func themeBackground() -> some View {
        modifier(ThemeBackgroundModifier())
    }
}

// Keep for backward compat
enum AccentColorOption: String, CaseIterable, Identifiable {
    case green
    case blue
    case orange

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .green: return Color(red: 0.2, green: 0.84, blue: 0.56)
        case .blue: return Color(red: 0.25, green: 0.52, blue: 0.96)
        case .orange: return Color(red: 1.0, green: 0.58, blue: 0.24)
        }
    }

    var displayName: String {
        switch self {
        case .green: return "Green"
        case .blue: return "Blue"
        case .orange: return "Orange"
        }
    }
}
