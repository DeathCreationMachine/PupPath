import SwiftData
import SwiftUI

struct LessonPlayerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var dogs: [DogRecord]
    @Query private var completions: [LessonCompletion]

    let route: LessonRoute
    @State private var remaining: Int = 0
    @State private var running = false
    @State private var timerTask: Task<Void, Never>?

    var body: some View {
        ScrollView {
            if let lesson = LessonLibrary.lesson(id: route.lessonID, in: model.lessons) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        PuppyMascot(mood: .proud, size: 88)
                        VStack(alignment: .leading) {
                            Text(lesson.title.resolved(languageCode: model.languageCode))
                                .font(Theme.title(.title2))
                            Text(lesson.summary.resolved(languageCode: model.languageCode))
                                .font(Theme.body())
                                .foregroundStyle(Theme.sub)
                        }
                    }

                    timerCard(minutes: lesson.minutes)

                    section(title: String(localized: "lesson.steps"), items: lesson.steps.resolved(languageCode: model.languageCode))
                    section(title: String(localized: "lesson.tips"), items: lesson.tips.resolved(languageCode: model.languageCode))
                    section(title: String(localized: "lesson.mistakes"), items: lesson.mistakes.resolved(languageCode: model.languageCode))

                    PrimaryButton(title: String(localized: "lesson.done")) {
                        guard let dog = model.activeDog(in: dogs) else { return }
                        model.markLessonDone(lesson: lesson, day: route.day, dog: dog, context: context, existing: completions)
                        dismiss()
                    }
                }
                .padding(20)
                .onAppear { remaining = lesson.minutes * 60 }
            } else {
                Text(String(localized: "lesson.missing"))
                    .padding()
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { timerTask?.cancel() }
    }

    private func timerCard(minutes: Int) -> some View {
        SoftCard {
            VStack(spacing: 10) {
                Text(timeLabel)
                    .font(Theme.title(.largeTitle))
                    .monospacedDigit()
                    .foregroundStyle(Theme.peachDeep)
                    .accessibilityLabel(String(localized: "lesson.timer"))
                HStack {
                    Button(running ? String(localized: "lesson.pause") : String(localized: "lesson.start")) {
                        running.toggle()
                        if running { startTimer() } else { timerTask?.cancel() }
                    }
                    .buttonStyle(PressStyle())
                    Spacer()
                    Button(String(localized: "lesson.reset")) {
                        running = false
                        timerTask?.cancel()
                        remaining = minutes * 60
                    }
                }
                .font(Theme.body(.headline))
                .foregroundStyle(Theme.peachDeep)
            }
        }
    }

    private var timeLabel: String {
        let minutes = remaining / 60
        let seconds = remaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func startTimer() {
        timerTask?.cancel()
        timerTask = Task {
            while !Task.isCancelled && remaining > 0 && running {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { break }
                remaining -= 1
            }
            running = false
        }
    }

    private func section(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(Theme.title(.title3))
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(Theme.body(.caption).weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 22, height: 22)
                        .background(Theme.peach, in: Circle())
                    Text(item)
                        .font(Theme.body())
                        .foregroundStyle(Theme.text)
                }
            }
        }
    }
}
