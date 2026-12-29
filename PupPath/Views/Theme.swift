import SwiftUI
import UIKit

enum Theme {
    static let peach = Color(red: 0.945, green: 0.478, blue: 0.420)
    static let peachDeep = Color(red: 0.820, green: 0.340, blue: 0.310)
    static let butter = Color(red: 0.980, green: 0.820, blue: 0.420)
    static let mint = Color(red: 0.420, green: 0.760, blue: 0.620)
    static let cocoa = Color(red: 0.290, green: 0.180, blue: 0.140)
    static let blush = Color(red: 0.980, green: 0.780, blue: 0.760)

    static let bg = adaptive(
        light: UIColor(red: 1.00, green: 0.965, blue: 0.945, alpha: 1),
        dark: UIColor(red: 0.145, green: 0.110, blue: 0.105, alpha: 1)
    )
    static let surface = adaptive(
        light: UIColor(red: 1.00, green: 0.990, blue: 0.980, alpha: 1),
        dark: UIColor(red: 0.210, green: 0.160, blue: 0.150, alpha: 1)
    )
    static let text = adaptive(
        light: UIColor(red: 0.290, green: 0.180, blue: 0.140, alpha: 1),
        dark: UIColor(red: 0.980, green: 0.940, blue: 0.910, alpha: 1)
    )
    static let sub = adaptive(
        light: UIColor(red: 0.290, green: 0.180, blue: 0.140, alpha: 0.62),
        dark: UIColor(red: 0.980, green: 0.940, blue: 0.910, alpha: 0.68)
    )
    static let line = adaptive(
        light: UIColor(white: 0, alpha: 0.08),
        dark: UIColor(white: 1, alpha: 0.12)
    )

    static let radius: CGFloat = 22

    static func title(_ style: Font.TextStyle = .largeTitle) -> Font {
        .system(style, design: .rounded).weight(.heavy)
    }

    static func body(_ style: Font.TextStyle = .body) -> Font {
        .system(style, design: .rounded)
    }

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { trait in
            trait.userInterfaceStyle == .dark ? dark : light
        })
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct PrimaryButton: View {
    var title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.body(.headline).weight(.bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 54)
                .background(Theme.peach, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

struct SoftCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .stroke(Theme.line, lineWidth: 1)
            )
    }
}
