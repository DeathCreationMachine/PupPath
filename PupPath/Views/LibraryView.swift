import SwiftUI

struct LibraryView: View {
    @Environment(AppModel.self) private var model
    @State private var route: LessonRoute?
    @State private var filter: LibraryFilter = .all

    var body: some View {
        NavigationStack {
            List {
                Picker(String(localized: "library.filter"), selection: $filter) {
                    Text(String(localized: "library.all")).tag(LibraryFilter.all)
                    Text(String(localized: "library.tricks")).tag(LibraryFilter.tricks)
                    Text(String(localized: "library.advanced")).tag(LibraryFilter.advanced)
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)

                ForEach(filtered) { lesson in
                    Button {
                        open(lesson)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(lesson.title.resolved(languageCode: model.languageCode))
                                    .font(Theme.body(.headline))
                                    .foregroundStyle(Theme.text)
                                Text(lesson.summary.resolved(languageCode: model.languageCode))
                                    .font(Theme.body(.caption))
                                    .foregroundStyle(Theme.sub)
                                    .lineLimit(2)
                            }
                            Spacer()
                            if isLocked(lesson) {
                                Image(systemName: "lock.fill").foregroundStyle(Theme.peach)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle(String(localized: "tab.tricks"))
            .navigationDestination(item: $route) { item in
                LessonPlayerView(route: item)
            }
        }
    }

    private var filtered: [Lesson] {
        switch filter {
        case .all: return model.lessons
        case .tricks: return model.lessons.filter(\.trick)
        case .advanced: return model.lessons.filter(\.advanced)
        }
    }

    private func isLocked(_ lesson: Lesson) -> Bool {
        if lesson.advanced { return AccessControl.isAdvancedLocked(isPro: model.purchases.isPro) }
        if lesson.trick { return AccessControl.isTrickLocked(isPro: model.purchases.isPro) }
        return false
    }

    private func open(_ lesson: Lesson) {
        if isLocked(lesson) {
            model.showPaywall = true
        } else {
            route = LessonRoute(lessonID: lesson.id, day: 0)
        }
    }
}

enum LibraryFilter: String, Hashable {
    case all, tricks, advanced
}
