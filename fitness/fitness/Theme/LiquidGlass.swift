import SwiftUI

// MARK: - Liquid Glass Card Modifier

struct LiquidGlassCard: ViewModifier {
    var tint: Color? = nil
    var interactive: Bool = true
    var cornerRadius: CGFloat = 16
    
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(
                    glassConfiguration,
                    in: .rect(cornerRadius: cornerRadius)
                )
        } else {
            content
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 8, y: 4)
                }
        }
    }
    
    @available(iOS 26.0, *)
    private var glassConfiguration: Glass {
        var glass = Glass.regular
        if let tint = tint {
            glass = glass.tint(tint)
        }
        if interactive {
            glass = glass.interactive()
        }
        return glass
    }
}

// MARK: - Liquid Glass Navigation Bar

struct LiquidGlassToolbar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
                .toolbarBackgroundVisibility(.visible, for: .navigationBar)
        } else {
            content
                .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
    }
}

// MARK: - Liquid Glass Tab Bar

struct LiquidGlassTabBar: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content
                .toolbarBackground(.ultraThinMaterial, for: .tabBar)
                .toolbarBackgroundVisibility(.visible, for: .tabBar)
        } else {
            content
                .toolbarBackground(.ultraThinMaterial, for: .tabBar)
        }
    }
}

// MARK: - Liquid Glass Sheet

struct LiquidGlassSheet: ViewModifier {
    func body(content: Content) -> some View {
        content
            .presentationBackground(.ultraThinMaterial)
    }
}

// MARK: - Liquid Glass Button Style

@available(iOS 26.0, *)
struct LiquidGlassButtonStyle: ButtonStyle {
    var tint: Color?
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background {
                Capsule()
                    .fill(.clear)
            }
            .glassEffect(
                .regular
                    .tint(tint ?? ThemeManager.shared.currentAccent)
                    .interactive(),
                in: .capsule
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - View Extensions

extension View {
    func liquidGlassCard(
        tint: Color? = nil,
        interactive: Bool = true,
        cornerRadius: CGFloat = 16
    ) -> some View {
        modifier(LiquidGlassCard(
            tint: tint,
            interactive: interactive,
            cornerRadius: cornerRadius
        ))
    }

    func liquidGlassToolbar() -> some View {
        modifier(LiquidGlassToolbar())
    }

    func liquidGlassTabBar() -> some View {
        modifier(LiquidGlassTabBar())
    }

    func liquidGlassSheet() -> some View {
        modifier(LiquidGlassSheet())
    }
}
// MARK: - Glass Container Namespace Helper

struct GlassContainerNamespace {
    static var workout: Namespace.ID?
    static var progress: Namespace.ID?
}

