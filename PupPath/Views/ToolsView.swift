import SwiftData
import SwiftUI

struct ToolsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    ClickerCard()
                    TreatCard()
                    PottyCard()
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle(String(localized: "tab.tools"))
        }
    }
}

struct ClickerCard: View {
    @Environment(AppModel.self) private var model
    @State private var pressed = false

    var body: some View {
        SoftCard {
            VStack(spacing: 14) {
                Text(String(localized: "clicker.title")).font(Theme.title(.title3))
                Text(String(localized: "clicker.help"))
                    .font(Theme.body(.subheadline))
                    .foregroundStyle(Theme.sub)
                    .multilineTextAlignment(.center)
                Button {
                    pressed = true
                    model.tapClicker()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { pressed = false }
                } label: {
                    ZStack {
                        Circle()
                            .fill(Theme.peach)
                            .frame(width: 168, height: 168)
                            .shadow(color: Theme.peach.opacity(0.35), radius: pressed ? 4 : 12, y: 6)
                        Text(String(localized: "clicker.tap"))
                            .font(Theme.title(.title))
                            .foregroundStyle(.white)
                    }
                    .scaleEffect(pressed ? 0.94 : 1)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "clicker.tap"))
                Text(String(format: String(localized: "clicker.count"), model.clickCount))
                    .font(Theme.body(.caption))
                    .foregroundStyle(Theme.sub)
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct TreatCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        SoftCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(String(localized: "treats.title")).font(Theme.title(.title3))
                    Text("\(model.treatCount)")
                        .font(Theme.title(.largeTitle))
                        .foregroundStyle(Theme.peachDeep)
                }
                Spacer()
                Button {
                    model.addTreat()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Theme.peach)
                }
                .accessibilityLabel(String(localized: "treats.add"))
                Button(String(localized: "treats.reset")) { model.resetTreats() }
                    .font(Theme.body(.caption))
            }
        }
    }
}

struct PottyCard: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \PottyRecord.timestamp, order: .reverse) private var records: [PottyRecord]
    @Query private var dogs: [DogRecord]

    var body: some View {
        SoftCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(String(localized: "potty.title")).font(Theme.title(.title3))
                HStack {
                    pottyButton(.pee, title: String(localized: "potty.pee"), color: Theme.butter)
                    pottyButton(.poop, title: String(localized: "potty.poop"), color: Theme.peach)
                    pottyButton(.accident, title: String(localized: "potty.accident"), color: Theme.mint)
                }
                insightBlock
                ForEach(dogRecords.prefix(6)) { record in
                    HStack {
                        Text(label(for: record.kind))
                        Spacer()
                        Text(record.timestamp, style: .time)
                            .foregroundStyle(Theme.sub)
                    }
                    .font(Theme.body(.subheadline))
                }
            }
        }
    }

    private var dogRecords: [PottyRecord] {
        guard let dog = model.activeDog(in: dogs) else { return [] }
        return records.filter { $0.dogID == dog.id }
    }

    private var insightBlock: some View {
        let insight = PottyInsights.insight(from: dogRecords.map(\.entry))
        return VStack(alignment: .leading, spacing: 4) {
            Text(String(localized: "potty.insight")).font(Theme.body(.headline))
            if insight.successCount + insight.accidentCount == 0 {
                Text(String(localized: "potty.empty")).foregroundStyle(Theme.sub)
            } else {
                Text(String(format: String(localized: "potty.rate"), Int(insight.successRate * 100)))
                if let hour = insight.busiestHour {
                    Text(String(format: String(localized: "potty.hour"), hour))
                }
                if let gap = insight.typicalGapMinutes {
                    Text(String(format: String(localized: "potty.gap"), gap))
                }
            }
        }
        .font(Theme.body(.subheadline))
        .foregroundStyle(Theme.text)
    }

    private func pottyButton(_ kind: PottyKind, title: String, color: Color) -> some View {
        Button {
            guard let dog = model.activeDog(in: dogs) else { return }
            model.logPotty(kind: kind, dog: dog, context: context)
        } label: {
            Text(title)
                .font(Theme.body(.headline))
                .foregroundStyle(Theme.cocoa)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 48)
                .background(color.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }

    private func label(for kind: PottyKind) -> String {
        switch kind {
        case .pee: return String(localized: "potty.pee")
        case .poop: return String(localized: "potty.poop")
        case .accident: return String(localized: "potty.accident")
        }
    }
}
