import SwiftUI

struct PaywallView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    var previewDog: DogRecord?

    @State private var selectedID: String = AppBrand.yearlyProductID

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        PuppyMascot(mood: .cheer, size: 92)
                        VStack(alignment: .leading) {
                            Text(String(localized: "paywall.title"))
                                .font(Theme.title(.title2))
                            Text(previewLine)
                                .font(Theme.body())
                                .foregroundStyle(Theme.sub)
                        }
                    }

                    benefit(String(localized: "paywall.benefit.plan"))
                    benefit(String(localized: "paywall.benefit.tricks"))
                    benefit(String(localized: "paywall.benefit.dogs"))
                    benefit(String(localized: "paywall.benefit.advanced"))

                    if model.purchases.plans.isEmpty {
                        Text(String(localized: "paywall.unavailable"))
                            .font(Theme.body(.footnote))
                            .foregroundStyle(Theme.sub)
                    }

                    ForEach(model.purchases.plans) { plan in
                        Button {
                            selectedID = plan.id
                        } label: {
                            SoftCard {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(LocalizedStringKey(plan.titleKey))
                                            .font(Theme.body(.headline))
                                            .foregroundStyle(Theme.text)
                                        Text("\(plan.priceText) \(String(localized: String.LocalizationValue(plan.periodKey)))")
                                            .font(Theme.body(.subheadline))
                                            .foregroundStyle(Theme.sub)
                                        if let trial = plan.trialText {
                                            Text(trial)
                                                .font(Theme.body(.caption))
                                                .foregroundStyle(Theme.peachDeep)
                                        }
                                    }
                                    Spacer()
                                    if plan.isBestValue {
                                        Text(String(localized: "paywall.best"))
                                            .font(Theme.body(.caption).weight(.bold))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Theme.butter, in: Capsule())
                                    }
                                    Image(systemName: selectedID == plan.id ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(Theme.peach)
                                }
                            }
                        }
                        .buttonStyle(PressStyle())
                    }

                    Text(String(localized: "paywall.terms"))
                        .font(Theme.body(.caption))
                        .foregroundStyle(Theme.sub)

                    PrimaryButton(title: String(localized: "paywall.continue")) {
                        Task {
                            let ok = await model.purchases.purchase(planID: selectedID)
                            if ok { dismiss() }
                        }
                    }

                    Button(String(localized: "paywall.restore")) {
                        Task { await model.purchases.restore() }
                    }
                    .frame(maxWidth: .infinity)

                    HStack {
                        Link(String(localized: "paywall.eula"), destination: AppBrand.eulaURL)
                        Spacer()
                        Link(String(localized: "paywall.privacy"), destination: AppBrand.privacyURL)
                    }
                    .font(Theme.body(.footnote))

                    if let message = model.purchases.statusMessage {
                        Text(message).font(Theme.body(.footnote)).foregroundStyle(Theme.sub)
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "paywall.close")) { dismiss() }
                }
            }
            .task { await model.purchases.refresh() }
        }
    }

    private var previewLine: String {
        if let previewDog {
            return String(format: String(localized: "paywall.preview"), previewDog.name)
        }
        return String(localized: "paywall.subtitle")
    }

    private func benefit(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "pawprint.fill").foregroundStyle(Theme.peach)
            Text(text).font(Theme.body())
        }
    }
}
