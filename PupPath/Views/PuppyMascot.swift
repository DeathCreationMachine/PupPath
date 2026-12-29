import SwiftUI

enum PuppyMood {
    case happy, proud, sleepy, cheer
}

struct PuppyMascot: View {
    var mood: PuppyMood = .happy
    var size: CGFloat = 160
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var bounce = false

    var body: some View {
        ZStack {
            ear(left: true)
            ear(left: false)
            Circle()
                .fill(Color(red: 0.98, green: 0.90, blue: 0.78))
                .frame(width: size * 0.78, height: size * 0.78)
            Circle()
                .fill(Color(red: 0.96, green: 0.78, blue: 0.58))
                .frame(width: size * 0.34, height: size * 0.28)
                .offset(y: size * 0.10)
            eye(offsetX: -size * 0.14)
            eye(offsetX: size * 0.14)
            Ellipse()
                .fill(Color(red: 0.18, green: 0.12, blue: 0.10))
                .frame(width: size * 0.12, height: size * 0.09)
                .offset(y: size * 0.06)
            mouth
            cheek(offsetX: -size * 0.22)
            cheek(offsetX: size * 0.22)
        }
        .frame(width: size, height: size)
        .offset(y: bounce && !reduceMotion ? -6 : 0)
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.55).repeatForever(autoreverses: true), value: bounce)
        .onAppear { bounce = mood == .cheer || mood == .happy }
        .accessibilityHidden(true)
    }

    private func ear(left: Bool) -> some View {
        Ellipse()
            .fill(Color(red: 0.86, green: 0.55, blue: 0.32))
            .frame(width: size * 0.28, height: size * 0.42)
            .rotationEffect(.degrees(left ? -28 : 28))
            .offset(x: left ? -size * 0.30 : size * 0.30, y: -size * 0.18)
    }

    private func eye(offsetX: CGFloat) -> some View {
        ZStack {
            Circle().fill(Color.white).frame(width: size * 0.16, height: size * 0.16)
            Circle().fill(Color(red: 0.16, green: 0.10, blue: 0.08)).frame(width: size * 0.10, height: size * 0.10)
            Circle().fill(Color.white).frame(width: size * 0.035, height: size * 0.035).offset(x: size * 0.02, y: -size * 0.02)
        }
        .offset(x: offsetX, y: -size * 0.04)
        .opacity(mood == .sleepy ? 0.35 : 1)
    }

    private var mouth: some View {
        Group {
            if mood == .sleepy {
                Capsule().fill(Theme.cocoa.opacity(0.5)).frame(width: size * 0.10, height: 3)
            } else {
                Capsule()
                    .fill(Color(red: 0.86, green: 0.38, blue: 0.42))
                    .frame(width: size * 0.16, height: size * 0.08)
            }
        }
        .offset(y: size * 0.16)
    }

    private func cheek(offsetX: CGFloat) -> some View {
        Circle()
            .fill(Theme.blush.opacity(0.85))
            .frame(width: size * 0.10, height: size * 0.10)
            .offset(x: offsetX, y: size * 0.08)
    }
}

struct PawPrint: View {
    var filled: Bool
    var body: some View {
        ZStack {
            Circle().frame(width: 18, height: 18).offset(y: 6)
            Circle().frame(width: 8, height: 8).offset(x: -10, y: -6)
            Circle().frame(width: 8, height: 8).offset(x: -3, y: -12)
            Circle().frame(width: 8, height: 8).offset(x: 5, y: -12)
            Circle().frame(width: 8, height: 8).offset(x: 12, y: -6)
        }
        .foregroundStyle(filled ? Theme.peach : Theme.peach.opacity(0.28))
        .frame(width: 36, height: 36)
    }
}

struct ConfettiBurst: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animate = false

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 10 : 1 / 30, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for index in 0..<28 {
                    let seed = Double(index)
                    let x = (sin(seed * 1.7 + t) * 0.5 + 0.5) * size.width
                    let y = ((t * 40 + seed * 18).truncatingRemainder(dividingBy: size.height + 20)) - 10
                    let rect = CGRect(x: x, y: y, width: 8, height: 12)
                    let color = [Theme.peach, Theme.butter, Theme.mint, Theme.blush][index % 4]
                    context.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(color))
                }
            }
        }
        .allowsHitTesting(false)
        .opacity(reduceMotion ? 0 : 1)
    }
}
