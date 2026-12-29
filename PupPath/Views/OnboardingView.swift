import PhotosUI
import SwiftData
import SwiftUI
import UIKit

struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context

    @State private var step = 0
    @State private var name = ""
    @State private var pickerItem: PhotosPickerItem?
    @State private var photo: UIImage?
    @State private var age: DogAge = .puppy
    @State private var size: DogSize = .medium
    @State private var goals: Set<TrainingGoal> = [.potty, .sitStayCome]

    var body: some View {
        VStack(spacing: 20) {
            PuppyMascot(mood: .happy, size: 140)
            Text(AppBrand.displayName)
                .font(Theme.title())
                .foregroundStyle(Theme.text)
            Text(String(localized: "onboard.tagline"))
                .font(Theme.body())
                .foregroundStyle(Theme.sub)
                .multilineTextAlignment(.center)

            TabView(selection: $step) {
                nameStep.tag(0)
                photoStep.tag(1)
                ageStep.tag(2)
                goalStep.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .frame(maxHeight: 360)

            PrimaryButton(title: step == 3 ? String(localized: "onboard.makePlan") : String(localized: "onboard.next")) {
                if step < 3 {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { step += 1 }
                } else {
                    save()
                }
            }
            .disabled(step == 0 && name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
        }
        .padding(.top, 24)
        .background(Theme.bg.ignoresSafeArea())
    }

    private var nameStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "onboard.nameTitle"))
                .font(Theme.title(.title2))
            TextField(String(localized: "onboard.namePlaceholder"), text: $name)
                .textFieldStyle(.roundedBorder)
                .font(Theme.body(.title3))
        }
        .padding(20)
    }

    private var photoStep: some View {
        VStack(spacing: 16) {
            Text(String(localized: "onboard.photoTitle"))
                .font(Theme.title(.title2))
            if let photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipShape(Circle())
            }
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text(String(localized: "onboard.pickPhoto"))
                    .font(Theme.body(.headline))
                    .foregroundStyle(Theme.peachDeep)
            }
            Text(String(localized: "onboard.photoOptional"))
                .font(Theme.body(.footnote))
                .foregroundStyle(Theme.sub)
        }
        .padding(20)
        .onChange(of: pickerItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self), let image = UIImage(data: data) {
                    photo = image
                }
            }
        }
    }

    private var ageStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(String(localized: "onboard.ageTitle"))
                .font(Theme.title(.title2))
            Picker(String(localized: "onboard.ageTitle"), selection: $age) {
                ForEach(DogAge.allCases) { value in
                    Text(LocalizedStringKey("age.\(value.rawValue)")).tag(value)
                }
            }
            .pickerStyle(.segmented)
            Text(String(localized: "onboard.sizeTitle"))
                .font(Theme.title(.title3))
            Picker(String(localized: "onboard.sizeTitle"), selection: $size) {
                ForEach(DogSize.allCases) { value in
                    Text(LocalizedStringKey("size.\(value.rawValue)")).tag(value)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(20)
    }

    private var goalStep: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text(String(localized: "onboard.goalsTitle"))
                    .font(Theme.title(.title2))
                ForEach(TrainingGoal.allCases) { goal in
                    Button {
                        if goals.contains(goal) { goals.remove(goal) } else { goals.insert(goal) }
                    } label: {
                        HStack {
                            Text(LocalizedStringKey("goal.\(goal.rawValue)"))
                                .foregroundStyle(Theme.text)
                            Spacer()
                            Image(systemName: goals.contains(goal) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(Theme.peach)
                        }
                        .padding(12)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(20)
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let dog = DogRecord(name: trimmed, age: age, size: size, goals: Array(goals))
        if let photo, let filename = PhotoStore.save(photo, dogID: dog.id) {
            dog.photoFilename = filename
        }
        model.finishOnboarding(dog: dog, context: context)
    }
}
