import SwiftData
import SwiftUI

struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Query private var dogs: [DogRecord]
    @Query private var completions: [LessonCompletion]
    @State private var selectedLesson: LessonRoute?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if let dog = model.activeDog(in: dogs) {
                        streakCard(dog)
                        todayLessons(dog)
                    } else {
                        Text(String(localized: "today.noDog"))
                            .foregroundStyle(Theme.sub)
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle(String(localized: "tab.today"))
            .navigationDestination(item: $selectedLesson) { route in
                LessonPlayerView(route: route)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            if let dog = model.activeDog(in: dogs), let image = PhotoStore.load(dog.photoFilename) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(Circle())
            } else {
                PuppyMascot(mood: .happy, size: 72)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(Theme.title(.title2))
                    .foregroundStyle(Theme.text)
                Text(String(localized: "today.subtitle"))
                    .font(Theme.body(.subheadline))
                    .foregroundStyle(Theme.sub)
            }
            Spacer()
        }
    }

    private var greeting: String {
        if let dog = model.activeDog(in: dogs) {
            return String(format: String(localized: "today.hello"), dog.name)
        }
        return AppBrand.displayName
    }

    private func streakCard(_ dog: DogRecord) -> some View {
        let dates = completions.filter { $0.dogID == dog.id }.map(\.completedAt)
        let streak = StreakCalculator.currentStreak(completionDates: dates)
        return SoftCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(localized: "today.streak"))
                        .font(Theme.body(.caption))
                        .foregroundStyle(Theme.sub)
                    Text("\(streak)")
                        .font(Theme.title(.largeTitle))
                        .foregroundStyle(Theme.peachDeep)
                }
                Spacer()
                Image(systemName: "flame.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Theme.butter)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func todayLessons(_ dog: DogRecord) -> some View {
        let plan = model.plan(for: dog)
        let doneDays = model.completedDayCount(for: dog, completions: completions)
        let dayIndex = min(doneDays + 1, 30)
        let day = plan.days[dayIndex - 1]
        let locked = AccessControl.isPlanDayLocked(day: day.day, isPro: model.purchases.isPro)

        return VStack(alignment: .leading, spacing: 12) {
            Text(String(format: String(localized: "today.day"), day.day))
                .font(Theme.title(.title3))
            ForEach(day.lessonIDs, id: \.self) { lessonID in
                if let lesson = LessonLibrary.lesson(id: lessonID, in: model.lessons) {
                    Button {
                        if locked {
                            model.showPaywall = true
                        } else {
                            selectedLesson = LessonRoute(lessonID: lesson.id, day: day.day)
                        }
                    } label: {
                        SoftCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lesson.title.resolved(languageCode: model.languageCode))
                                        .font(Theme.body(.headline))
                                        .foregroundStyle(Theme.text)
                                    Text(String(format: String(localized: "today.minutes"), lesson.minutes))
                                        .font(Theme.body(.caption))
                                        .foregroundStyle(Theme.sub)
                                }
                                Spacer()
                                Image(systemName: locked ? "lock.fill" : "chevron.forward")
                                    .foregroundStyle(Theme.peach)
                            }
                        }
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }
}

struct LessonRoute: Hashable, Identifiable {
    var lessonID: String
    var day: Int
    var id: String { "\(day)-\(lessonID)" }
}
