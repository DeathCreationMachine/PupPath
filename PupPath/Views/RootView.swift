import SwiftData
import SwiftUI
import StoreKit

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \DogRecord.createdAt) private var dogs: [DogRecord]

    var body: some View {
        Group {
            if model.didFinishOnboarding || !dogs.isEmpty {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .task {
            await model.bootstrap(context: context)
        }
        .sheet(isPresented: Binding(
            get: { model.showPaywall },
            set: { model.showPaywall = $0 }
        )) {
            PaywallView(previewDog: model.activeDog(in: dogs))
        }
        .overlay {
            if let celebration = model.celebration {
                CelebrationView(state: celebration) {
                    model.celebration = nil
                    if model.pendingRating {
                        model.pendingRating = false
                        requestReview()
                    }
                }
            }
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label(String(localized: "tab.today"), systemImage: "sun.max.fill") }
            PathMapView()
                .tabItem { Label(String(localized: "tab.path"), systemImage: "map.fill") }
            ToolsView()
                .tabItem { Label(String(localized: "tab.tools"), systemImage: "hand.tap.fill") }
            LibraryView()
                .tabItem { Label(String(localized: "tab.tricks"), systemImage: "sparkles") }
            SettingsView()
                .tabItem { Label(String(localized: "tab.settings"), systemImage: "gearshape.fill") }
        }
        .tint(Theme.peach)
    }
}
