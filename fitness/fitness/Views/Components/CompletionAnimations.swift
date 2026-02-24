import SwiftUI
import SwiftData
import UIKit

// MARK: - Stamp Slam (Set Complete)

struct StampSlamView: View {
    @State private var stamped = false
    @State private var ringScale: CGFloat = 0.3
    @State private var ringOpacity: Double = 1
    @State private var flashOpacity: Double = 0.6

    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            // Screen flash
            Color.white
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Shockwave ring
            Circle()
                .strokeBorder(ThemeManager.shared.currentAccent, lineWidth: 3)
                .scaleEffect(ringScale)
                .opacity(ringOpacity)

            // Stamp checkmark
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60, weight: .black))
                .foregroundStyle(ThemeManager.shared.currentAccent)
                .scaleEffect(stamped ? 1 : 3)
                .opacity(stamped ? 1 : 0)
        }
        .allowsHitTesting(false)
        .onAppear {
            Haptics.heavy()

            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                stamped = true
            }
            withAnimation(.easeOut(duration: 0.4)) {
                ringScale = 2.5
                ringOpacity = 0
            }
            withAnimation(.easeOut(duration: 0.1)) {
                flashOpacity = 0
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                onDismiss()
            }
        }
    }
}

// MARK: - Ground Pound (Exercise Complete)

struct GroundPoundView: View {
    @State private var shakeOffset: CGFloat = 0
    @State private var showText = false
    @State private var rings: [RingState] = []
    @State private var particles: [Particle] = []

    var onDismiss: () -> Void

    struct RingState: Identifiable {
        let id = UUID()
        var scale: CGFloat = 0.2
        var opacity: Double = 1
    }

    var body: some View {
        ZStack {
            // Shockwave rings
            ForEach(rings) { ring in
                Circle()
                    .strokeBorder(ThemeManager.shared.currentAccent, lineWidth: 2)
                    .scaleEffect(ring.scale)
                    .opacity(ring.opacity)
            }

            // Debris particles
            ForEach(particles) { particle in
                Rectangle()
                    .fill(ThemeManager.shared.currentAccent)
                    .frame(width: particle.size, height: particle.size)
                    .rotationEffect(.degrees(particle.rotation))
                    .offset(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
            }

            // DONE text
            Text(L("workout.done", defaultValue: "DONE"))
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(ThemeManager.shared.currentAccent)
                .scaleEffect(showText ? 1 : 2.5)
                .opacity(showText ? 1 : 0)
        }
        .offset(x: shakeOffset)
        .allowsHitTesting(false)
        .onAppear {
            Haptics.success()
            triggerShake()
            spawnRings()
            spawnParticles()

            withAnimation(.spring(response: 0.3, dampingFraction: 0.5).delay(0.15)) {
                showText = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                onDismiss()
            }
        }
    }

    private func triggerShake() {
        let duration = 0.06
        let offsets: [CGFloat] = [4, -4, 3, -3, 2, -2, 0]
        for (i, val) in offsets.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + duration * Double(i)) {
                withAnimation(.linear(duration: duration)) {
                    shakeOffset = val
                }
            }
        }
    }

    private func spawnRings() {
        for i in 0..<3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.12) {
                var ring = RingState()
                rings.append(ring)
                let idx = rings.count - 1
                withAnimation(.easeOut(duration: 0.5)) {
                    rings[idx].scale = 3.0
                    rings[idx].opacity = 0
                }
            }
        }
    }

    private func spawnParticles() {
        for i in 0..<10 {
            let angle = Double(i) / 10.0 * .pi * 2
            let distance: CGFloat = CGFloat.random(in: 80...160)
            var p = Particle(
                size: CGFloat.random(in: 4...10),
                rotation: Double.random(in: 0...360)
            )
            particles.append(p)
            let idx = particles.count - 1

            withAnimation(.easeOut(duration: 0.6).delay(0.05)) {
                particles[idx].x = cos(angle) * distance
                particles[idx].y = sin(angle) * distance
                particles[idx].rotation += Double.random(in: 90...360)
                particles[idx].opacity = 0
            }
        }
    }
}

// MARK: - Victory Explosion (Workout Complete)

struct VictoryExplosionView: View {
    let session: WorkoutSession?
    var onDismiss: () -> Void

    @State private var particles: [Particle] = []
    @State private var showTitle = false
    @State private var showStats = false
    @State private var showButton = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            // Particle burst
            ForEach(particles) { particle in
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
                    .offset(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
            }

            VStack(spacing: 24) {
                Spacer()

                // Title
                VStack(spacing: 8) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 50))
                        .foregroundStyle(.yellow)

                    Text(L("workout.workoutComplete", defaultValue: "WORKOUT\nCOMPLETE"))
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white)
                }
                .scaleEffect(showTitle ? 1 : 0)
                .opacity(showTitle ? 1 : 0)

                // Stats
                if let session {
                    VStack(spacing: 12) {
                        statRow(L("workout.duration", defaultValue: "Duration"), value: session.formattedDuration)
                        statRow(L("common.exercises", defaultValue: "Exercises"), value: "\(session.exerciseLogs.filter(\.isCompleted).count)")
                        statRow(L("workout.totalSets", defaultValue: "Total Sets"), value: "\(session.exerciseLogs.flatMap(\.setLogs).filter(\.isCompleted).count)")
                        statRow(L("workout.volume", defaultValue: "Volume"), value: String(format: "%.0f kg", session.totalVolume))
                    }
                    .opacity(showStats ? 1 : 0)
                    .offset(y: showStats ? 0 : 20)
                }

                Spacer()

                // Continue button
                Button {
                    onDismiss()
                } label: {
                    Text(L("workout.continue", defaultValue: "CONTINUE"))
                        .font(.headline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(ThemeManager.shared.currentAccent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 32)
                .opacity(showButton ? 1 : 0)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            Haptics.success()
            burstParticles()

            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).delay(0.2)) {
                showTitle = true
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.7)) {
                showStats = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(1.5)) {
                showButton = true
            }
        }
    }

    private func statRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.headline)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 40)
    }

    private func burstParticles() {
        for i in 0..<35 {
            let angle = Double(i) / 35.0 * .pi * 2 + Double.random(in: -0.2...0.2)
            let distance = CGFloat.random(in: 120...300)
            let colors: [Color] = [.yellow, .orange, .red, ThemeManager.shared.currentAccent, .white]
            var p = Particle(
                size: CGFloat.random(in: 4...12),
                color: colors[i % colors.count]
            )
            particles.append(p)
            let idx = particles.count - 1

            withAnimation(.easeOut(duration: Double.random(in: 0.8...1.4))) {
                particles[idx].x = cos(angle) * distance
                particles[idx].y = sin(angle) * distance
                particles[idx].opacity = 0
            }
        }
    }
}

// MARK: - Shared Particle Model

struct Particle: Identifiable {
    let id = UUID()
    var size: CGFloat = 6
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rotation: Double = 0
    var opacity: Double = 1
    var color: Color = ThemeManager.shared.currentAccent
}

// MARK: - Haptics

enum Haptics {
    static func heavy() {
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
