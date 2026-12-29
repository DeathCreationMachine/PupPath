import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var dogs: [DogRecord]
    @State private var showAddDog = false
    @State private var languageNeedsRestart = false
    @State private var newName = ""
    @State private var newAge: DogAge = .adult
    @State private var newSize: DogSize = .medium

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "settings.dogs")) {
                    ForEach(dogs) { dog in
                        Button {
                            model.setActiveDog(dog, dogs: dogs, context: context)
                        } label: {
                            HStack {
                                Text(dog.name)
                                Spacer()
                                if dog.isActive {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.peach)
                                }
                            }
                        }
                    }
                    Button(String(localized: "settings.addDog")) {
                        if AccessControl.canAddDog(currentCount: dogs.count, isPro: model.purchases.isPro) {
                            showAddDog = true
                        } else {
                            model.showPaywall = true
                        }
                    }
                }

                Section(String(localized: "settings.reminders")) {
                    Toggle(String(localized: "settings.lessonReminder"), isOn: Binding(
                        get: { model.lessonReminderOn },
                        set: { value in
                            model.lessonReminderOn = value
                            Task { await enableRemindersIfNeeded() }
                        }
                    ))
                    if model.lessonReminderOn {
                        DatePicker(
                            String(localized: "settings.lessonTime"),
                            selection: lessonTimeBinding,
                            displayedComponents: .hourAndMinute
                        )
                    }
                    Toggle(String(localized: "settings.pottyReminder"), isOn: Binding(
                        get: { model.pottyReminderOn },
                        set: { value in
                            model.pottyReminderOn = value
                            Task { await enableRemindersIfNeeded() }
                        }
                    ))
                }

                Section(String(localized: "settings.play")) {
                    Toggle(String(localized: "settings.sounds"), isOn: Binding(
                        get: { model.soundsEnabled },
                        set: { model.soundsEnabled = $0; model.persistSettings() }
                    ))
                    Toggle(String(localized: "settings.haptics"), isOn: Binding(
                        get: { model.hapticsEnabled },
                        set: { model.hapticsEnabled = $0; model.persistSettings() }
                    ))
                }

                Section(String(localized: "settings.appearance")) {
                    Picker(String(localized: "settings.appearance"), selection: Binding(
                        get: { model.appearance },
                        set: { model.appearance = $0; model.persistSettings() }
                    )) {
                        Text(String(localized: "settings.system")).tag(AppearanceMode.system)
                        Text(String(localized: "settings.light")).tag(AppearanceMode.light)
                        Text(String(localized: "settings.dark")).tag(AppearanceMode.dark)
                    }
                    Picker(String(localized: "settings.language"), selection: Binding(
                        get: { model.language },
                        set: { value in
                            model.applyLanguage(value)
                            languageNeedsRestart = true
                        }
                    )) {
                        Text(String(localized: "settings.system")).tag(AppLanguage.system)
                        Text("English").tag(AppLanguage.english)
                        Text("العربية").tag(AppLanguage.arabic)
                    }
                    if languageNeedsRestart {
                        Text(String(localized: "settings.restart"))
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section(String(localized: "settings.pro")) {
                    Button(String(localized: "settings.unlock")) { model.showPaywall = true }
                    Button(String(localized: "paywall.restore")) {
                        Task { await model.purchases.restore() }
                    }
                    if model.purchases.isPro {
                        Text(String(localized: "settings.proOn"))
                    }
                }

                Section(String(localized: "settings.about")) {
                    Link(String(localized: "settings.support"), destination: AppBrand.supportURL)
                    Link(String(localized: "paywall.privacy"), destination: AppBrand.privacyURL)
                    Link(String(localized: "settings.terms"), destination: AppBrand.termsURL)
                    Link(String(localized: "paywall.eula"), destination: AppBrand.eulaURL)
                    Text(AppBrand.supportEmail)
                    Text(AppBrand.copyright)
                    Text(String(format: String(localized: "settings.disclaimer")))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(String(localized: "tab.settings"))
            .sheet(isPresented: $showAddDog) {
                NavigationStack {
                    Form {
                        TextField(String(localized: "onboard.namePlaceholder"), text: $newName)
                        Picker(String(localized: "onboard.ageTitle"), selection: $newAge) {
                            ForEach(DogAge.allCases) { Text(LocalizedStringKey("age.\($0.rawValue)")).tag($0) }
                        }
                        Picker(String(localized: "onboard.sizeTitle"), selection: $newSize) {
                            ForEach(DogSize.allCases) { Text(LocalizedStringKey("size.\($0.rawValue)")).tag($0) }
                        }
                    }
                    .navigationTitle(String(localized: "settings.addDog"))
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(String(localized: "paywall.close")) { showAddDog = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button(String(localized: "settings.save")) { addDog() }
                                .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
            }
        }
    }

    private var lessonTimeBinding: Binding<Date> {
        Binding(
            get: {
                var comps = DateComponents()
                comps.hour = model.lessonHour
                comps.minute = model.lessonMinute
                return Calendar.current.date(from: comps) ?? Date()
            },
            set: { date in
                let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
                model.lessonHour = comps.hour ?? 18
                model.lessonMinute = comps.minute ?? 0
                model.refreshReminders(dogName: model.activeDog(in: dogs)?.name ?? AppBrand.displayName)
            }
        )
    }

    private func enableRemindersIfNeeded() async {
        if model.lessonReminderOn || model.pottyReminderOn {
            let granted = await NotificationService.requestPermission()
            if !granted {
                model.lessonReminderOn = false
                model.pottyReminderOn = false
            }
        }
        model.refreshReminders(dogName: model.activeDog(in: dogs)?.name ?? AppBrand.displayName)
    }

    private func addDog() {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        for dog in dogs { dog.isActive = false }
        let dog = DogRecord(name: name, age: newAge, size: newSize, goals: TrainingGoal.allCases)
        context.insert(dog)
        try? context.save()
        newName = ""
        showAddDog = false
    }
}
