import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = ThemeManager.shared.currentAccent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(AppFont.cardLabel)
                    .foregroundStyle(.secondary)
            }

            Text(value)
                .font(AppFont.metric)
                .foregroundStyle(.primary)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(tint: color.opacity(0.1), interactive: true, cornerRadius: 12)
    }
}

struct LargeStatCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    var color: Color = ThemeManager.shared.currentAccent

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundStyle(color)

            Text(value)
                .font(AppFont.hero(48))
                .contentTransition(.numericText())

            Text(title)
                .font(AppFont.cardLabel)

            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(AppFont.unit)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(tint: color.opacity(0.1), interactive: true, cornerRadius: 16)
    }
}
