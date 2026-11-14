import SwiftUI

struct VacationModeView: View {
    @AppStorage("vacationWateringLookAheadDays") private var lookAheadDays = 7
    @EnvironmentObject private var store: PlantStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date.now

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: 12, alignment: .top),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
    }

    var body: some View {
        let entries = wateringForecast()

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                lookAheadControl

                Text("Watering forecast")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)

                if entries.isEmpty {
                    Text("No watering due in this window.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Check the soil before watering early.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(entries) { entry in
                            forecastCard(entry)
                        }
                    }
                }
            }
            .padding(18)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Vacation Mode")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { now = .now }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { now = .now }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            now = .now
        }
    }

    private var lookAheadControl: some View {
        VStack(alignment: .leading, spacing: 8) {
            Stepper(value: $lookAheadDays, in: 1...30) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Look ahead")
                    Group {
                        if lookAheadDays == 1 {
                            Text("1 day")
                        } else {
                            Text("\(lookAheadDays) days")
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))

            Text("Includes plants with a watering reminder due now or within this window.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private func wateringForecast() -> [ForecastEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        let season = WateringSeason.active

        return store.plants.compactMap { plant -> ForecastEntry? in
            guard let dueDate = plant.nextWateringReminderDate(now: now, calendar: calendar, season: season),
                  let daysUntilDue = calendar.dateComponents(
                    [.day], from: today, to: calendar.startOfDay(for: dueDate)
                  ).day,
                  daysUntilDue <= lookAheadDays else { return nil }

            return ForecastEntry(plant: plant, dueDate: dueDate, daysUntilDue: daysUntilDue)
        }
        .sorted {
            if $0.dueDate != $1.dueDate { return $0.dueDate < $1.dueDate }
            return $0.plant.name.localizedStandardCompare($1.plant.name) == .orderedAscending
        }
    }

    private func forecastCard(_ entry: ForecastEntry) -> some View {
        let wateredToday = entry.plant.lastWatered.map {
            Calendar.current.isDate($0, inSameDayAs: now)
        } ?? false

        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink {
                PlantDetailView(plant: entry.plant)
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            PlantPhoto(photo: entry.plant.gardenCardPhoto, cornerRadius: 0)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 7) {
                        Text(entry.plant.name)
                            .font(.headline)
                        Text(entry.dueStatus)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 11)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if wateredToday {
                Text("Watered today")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 6)
                    .frame(minHeight: 44)
                    .padding(.horizontal, 12)
            } else {
                Button {
                    store.water(entry.plant)
                    now = .now
                } label: {
                    Text("Water now")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color(red: 0.08, green: 0.39, blue: 0.68))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.blue.opacity(0.12), in: Capsule())
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
            }
        }
        .lineLimit(1)
        .truncationMode(.tail)
        .padding(8)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
    }

    private struct ForecastEntry: Identifiable {
        let plant: Plant
        let dueDate: Date
        let daysUntilDue: Int

        var id: UUID { plant.id }

        var dueStatus: LocalizedStringKey {
            switch daysUntilDue {
            case ..<0: "Overdue"
            case 0: "Due today"
            case 1: "Tomorrow"
            default: "In \(daysUntilDue) days"
            }
        }
    }
}
