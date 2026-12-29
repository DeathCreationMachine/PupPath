import SwiftUI

struct CelebrationView: View {
    let state: CelebrationState
    var onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.28).ignoresSafeArea()
            ConfettiBurst().ignoresSafeArea()
            VStack(spacing: 16) {
                PuppyMascot(mood: .cheer, size: 150)
                Text(String(localized: "celebrate.title"))
                    .font(Theme.title(.title))
                Text(String(format: String(localized: "celebrate.body"), state.dogName, state.lessonTitle))
                    .font(Theme.body())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.sub)
                PrimaryButton(title: String(localized: "celebrate.close"), action: onClose)
            }
            .padding(24)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(28)
        }
        .accessibilityAddTraits(.isModal)
    }
}
