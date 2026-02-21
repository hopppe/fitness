import SwiftUI

struct SelectionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 40)
                    .foregroundStyle(isSelected ? ThemeManager.shared.currentAccent : .secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? ThemeManager.shared.currentAccent : Color(.tertiaryLabel))
            }
            .padding(16)
            .background {
                if #available(iOS 26.0, *) {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.clear)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    isSelected ? ThemeManager.shared.currentAccent : .clear,
                                    lineWidth: 1.5
                                )
                        }
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ?
                              ThemeManager.shared.currentAccent.opacity(0.1) :
                                ThemeManager.shared.cardBackground)
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    isSelected ? ThemeManager.shared.currentAccent : .clear,
                                    lineWidth: 1.5
                                )
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .liquidGlassCard(
            tint: isSelected ? ThemeManager.shared.currentAccent.opacity(0.1) : nil,
            interactive: true,
            cornerRadius: 12
        )
    }
}
