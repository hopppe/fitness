import SwiftUI

enum AppFont {
    /// Hero metrics — 1RM, VO2max, timer. Bold, monospaced digits.
    static func hero(_ size: CGFloat = 56) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    /// Stat card values — bold, monospaced digits.
    static let metric: Font = .system(.title2, design: .rounded, weight: .bold).monospacedDigit()

    /// Uppercase + tracked section titles.
    static let sectionHeader: Font = .system(.footnote, design: .rounded, weight: .semibold)

    /// Card labels — subheadline, rounded, medium.
    static let cardLabel: Font = .system(.subheadline, design: .rounded, weight: .medium)

    /// Units — kg, ml/kg/min.
    static let unit: Font = .system(.caption2, design: .rounded, weight: .medium)
}

extension View {
    func sectionHeaderStyle() -> some View {
        self
            .font(AppFont.sectionHeader)
            .textCase(.uppercase)
            .tracking(1.5)
            .foregroundStyle(.secondary)
    }
}
