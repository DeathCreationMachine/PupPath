import SwiftData
import SwiftUI

@main
struct PupPathApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(\.layoutDirection, LanguageSettings.isRTL ? .rightToLeft : .leftToRight)
                .environment(\.locale, Locale(identifier: LanguageSettings.resolvedCode()))
                .preferredColorScheme(model.appearance.colorScheme)
        }
        .modelContainer(for: [DogRecord.self, LessonCompletion.self, PottyRecord.self])
    }
}
