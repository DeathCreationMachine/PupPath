import SwiftData
import SwiftUI

struct PathMapView: View {
    @Environment(AppModel.self) private var model
    @Query private var dogs: [DogRecord]
    @Query private var completions: [LessonCompletion]
    @Query private var potty: [PottyRecord]
    @State private var route: LessonRoute?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let dog = model.activeDog(in: dogs) {
                        badgeRow(dog)
                        trail(dog)
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle(String(localized: "tab.path"))
            .navigationDestination(item: $route) { item in
                LessonPlayerView(route: item)
            }
        }
    }

    private func badgeRow(_ dog: DogRecord) -> some View {
        let doneDays = model.completedDayCount(for: dog, completions: completions)
        let dates = completions.filter { $0.dogID == dog.id }.map(\.completedAt)
        let streak = StreakCalculator.currentStreak(completionDates: dates)
        let pottySuccess = potty.filter { $0.dogID == dog.id && $0.kind.isSuccess }.count
        let tricks = completions.filter { item in
            item.dogID == dog.id && (LessonLibrary.lesson(id: item.lessonID, in: model.lessons)?.trick ?? false)
        }.count
        let earned = BadgeCatalog.earned(
            completedDays: doneDays,
            streak: streak,
            pottySuccesses: pottySuccess,
            clickCount: model.clickCount,
            tricksCompleted: tricks
        )
        return SoftCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(String(localized: "path.badges")).font(Theme.title(.title3))
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 10)], spacing: 10) {
                    ForEach(BadgeCatalog.all) { badge in
                        VStack(spacing: 6) {
                            Image(systemName: badge.symbol)
                                .font(.title2)
                                .foregroundStyle(earned.contains(badge.id) ? Theme.peach : Theme.sub)
                            Text(LocalizedStringKey(badge.titleKey))
                                .font(Theme.body(.caption2))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(Theme.text)
                        }
                        .opacity(earned.contains(badge.id) ? 1 : 0.45)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }

    private func trail(_ dog: DogRecord) -> some View {
        let plan = model.plan(for: dog)
        return VStack(alignment: .leading, spacing: 0) {
            Text(String(localized: "path.trail")).font(Theme.title(.title3)).padding(.bottom, 8)
            ForEach(plan.days) { day in
                let complete = model.isDayComplete(day, dog: dog, completions: completions)
                let locked = AccessControl.isPlanDayLocked(day: day.day, isPro: model.purchases.isPro)
                HStack(alignment: .top, spacing: 12) {
                    VStack {
                        PawPrint(filled: complete)
                        if day.day < 30 {
                            Rectangle()
                                .fill(complete ? Theme.peach.opacity(0.5) : Theme.line)
                                .frame(width: 4, height: 28)
                        }
                    }
                    Button {
                        if locked {
                            model.showPaywall = true
                        } else if let first = day.lessonIDs.first {
                            route = LessonRoute(lessonID: first, day: day.day)
                        }
                    } label: {
                        SoftCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(String(format: String(localized: "today.day"), day.day))
                                        .font(Theme.body(.headline))
                                        .foregroundStyle(Theme.text)
                                    Text(dayTitle(day))
                                        .font(Theme.body(.caption))
                                        .foregroundStyle(Theme.sub)
                                }
                                Spacer()
                                if locked {
                                    Image(systemName: "lock.fill").foregroundStyle(Theme.peach)
                                } else if complete {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.mint)
                                }
                            }
                        }
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }

    private func dayTitle(_ day: PlanDay) -> String {
        day.lessonIDs.compactMap { LessonLibrary.lesson(id: $0, in: model.lessons)?.title.resolved(languageCode: model.languageCode) }
            .joined(separator: " · ")
    }
}
