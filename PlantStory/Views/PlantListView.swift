import SwiftUI

struct PlantListView: View {
    @EnvironmentObject private var store: PlantStore
    @EnvironmentObject private var appNavigation: AppNavigationStore
    @State private var showingAddPlant = false
    @State private var plantToDelete: Plant?
    @State private var searchText = ""
    @State private var gardenView: GardenViewMode = .plants
    @State private var sortOption: PlantSortOption = .acquiredDate
    @State private var sortDirection: PlantSortDirection = .descending
    @AppStorage(GardenGridLayout.storageKey) private var gardenGridLayoutCode = GardenGridLayout.twoColumns.rawValue
    @AppStorage(WateringSeason.storageKey) private var activeSeasonCode = WateringSeason.suggested().rawValue
    @Namespace private var gardenViewSelection

    private let warmCard = Color(red: 0.98, green: 0.91, blue: 0.76)
    private let ink = Color(red: 0.045, green: 0.16, blue: 0.19)
    private let botanical = Color(red: 0.08, green: 0.45, blue: 0.24)
    private let forest = Color(red: 0.035, green: 0.20, blue: 0.105)
    private let panel = Color(red: 0.105, green: 0.31, blue: 0.19)
    private let lime = Color(red: 0.36, green: 0.82, blue: 0.12)
    private var gardenGridLayout: GardenGridLayout {
        GardenGridLayout(rawValue: gardenGridLayoutCode) ?? .twoColumns
    }

    private var activeSeason: WateringSeason {
        WateringSeason(rawValue: activeSeasonCode) ?? .suggested()
    }

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(
                .flexible(minimum: 0),
                spacing: gardenGridLayout.columnSpacing,
                alignment: .top
            ),
            count: gardenGridLayout.columnCount
        )
    }

    private var visiblePlants: [Plant] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filteredPlants: [Plant]
        if query.isEmpty {
            filteredPlants = store.plants
        } else {
            filteredPlants = store.plants.filter {
                $0.name.localizedCaseInsensitiveContains(query) ||
                ($0.otherName?.localizedCaseInsensitiveContains(query) ?? false) ||
                $0.species.localizedCaseInsensitiveContains(query) ||
                ($0.location?.localizedCaseInsensitiveContains(query) ?? false)
            }
        }
        return filteredPlants.sorted { sortOption.precedes($0, $1, direction: sortDirection) }
    }

    private var locationSections: [PlantLocationSection] {
        let grouped = Dictionary(grouping: visiblePlants) { plant in
            normalizedLocationKey(for: plant.location)
        }

        return grouped.map { key, plants in
            PlantLocationSection(
                id: key.map { "location:\($0)" } ?? "unassigned",
                title: displayLocation(from: plants.first?.location)
                    ?? AppLocalization.string("No location"),
                plants: plants,
                isUnassigned: key == nil
            )
        }
        .sorted { left, right in
            if left.isUnassigned != right.isUnassigned {
                return !left.isUnassigned
            }
            return left.title.localizedStandardCompare(right.title) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack(path: $appNavigation.gardenPath) {
            Group {
                if store.plants.isEmpty {
                    emptyLanding
                } else if gardenView == .plants {
                    populatedGarden
                } else {
                    GardenCareCalendar(gardenHeader: gardenHeader, forest: forest, panel: panel, lime: lime)
                }
            }
            .animation(.easeInOut(duration: 0.2), value: gardenView)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                if let plant = store.plants.first(where: { $0.id == id }) {
                    PlantDetailView(plant: plant)
                        .toolbar(.visible, for: .navigationBar)
                }
            }
            .sheet(isPresented: $showingAddPlant) {
                NavigationStack { PlantFormView() }
            }
            .confirmationDialog(
                "Delete \(plantToDelete?.name ?? "this plant")?",
                isPresented: Binding(
                    get: { plantToDelete != nil },
                    set: { if !$0 { plantToDelete = nil } }
                ),
                titleVisibility: .visible
            ) {
                Button("Delete plant", role: .destructive) {
                    if let plantToDelete { store.delete(plantToDelete) }
                    plantToDelete = nil
                }
                Button("Cancel", role: .cancel) { plantToDelete = nil }
            } message: {
                Text("Its notes, photos, watering history, and fertilizing history will also be removed.")
            }
        }
    }

    private var populatedGarden: some View {
        ZStack {
            forest.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    gardenHeader

                    searchField

                    HStack(spacing: 8) {
                        Text("Your collection")
                            .font(.system(.title3, design: .serif, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()

                        Menu {
                            Picker("Sort plants", selection: $sortOption) {
                                ForEach(PlantSortOption.allCases) { option in
                                    Label(option.title, systemImage: option.icon)
                                    .tag(option)
                                }
                            }

                            Divider()

                            Picker("Sort direction", selection: $sortDirection) {
                                ForEach(PlantSortDirection.allCases) { direction in
                                    Label(direction.title, systemImage: direction.icon)
                                        .tag(direction)
                                }
                            }
                        } label: {
                            Label("Sort", systemImage: "arrow.up.arrow.down")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(lime)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(.white.opacity(0.09), in: Capsule())
                        }
                        .accessibilityLabel("Sort plants")
                        .accessibilityValue("\(sortOption.title), \(sortDirection.title)")

                        Menu {
                            Picker("Plant layout", selection: $gardenGridLayoutCode) {
                                ForEach(GardenGridLayout.allCases) { layout in
                                    Label(layout.title, systemImage: layout.icon)
                                        .tag(layout.rawValue)
                                }
                            }
                        } label: {
                            Image(systemName: gardenGridLayout.icon)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(lime)
                                .frame(width: 30, height: 28)
                                .background(.white.opacity(0.09), in: Capsule())
                                .padding(.horizontal, 7)
                                .padding(.vertical, 8)
                                .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Plant layout")
                        .accessibilityValue(gardenGridLayout.title)

                        Text("\(visiblePlants.count)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(lime)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.white.opacity(0.09), in: Capsule())
                    }

                    if visiblePlants.isEmpty {
                        noSearchResults
                    } else {
                        LazyVStack(alignment: .leading, spacing: 26) {
                            ForEach(locationSections) { section in
                                VStack(alignment: .leading, spacing: 12) {
                                    locationHeader(section)

                                    LazyVGrid(
                                        columns: columns,
                                        alignment: .leading,
                                        spacing: gardenGridLayout.rowSpacing
                                    ) {
                                        ForEach(section.plants) { plant in
                                            gardenCard(for: plant)
                                                .accessibilityHidden(true)
                                                .overlay {
                                                    NavigationLink(value: plant.id) {
                                                        Color.clear
                                                            .contentShape(Rectangle())
                                                    }
                                                    .buttonStyle(.plain)
                                                    .accessibilityLabel(
                                                        gardenCardAccessibilityLabel(for: plant)
                                                    )
                                                    .accessibilityValue(
                                                        plant.isDeceased ? "In memory" : "Growing"
                                                    )
                                                    .accessibilityHint("Opens plant details")
                                                }
                                                .contextMenu {
                                                    Button("Delete", systemImage: "trash", role: .destructive) {
                                                        plantToDelete = plant
                                                    }
                                                }
                                        }
                                    }
                                }
                            }
                        }
                        .animation(.easeInOut(duration: 0.2), value: sortOption)
                        .animation(.easeInOut(duration: 0.2), value: sortDirection)
                        .animation(.easeInOut(duration: 0.2), value: gardenGridLayout)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 36)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var gardenHeader: some View {
        VStack(alignment: .leading, spacing: 22) {
            header
            viewPicker
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("My Garden")
                    .font(.system(size: 36, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                Text(collectionSubtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.68))
            }
            Spacer()
            Button {
                showingAddPlant = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(forest)
                    .frame(width: 54, height: 54)
                    .background(lime, in: Circle())
                    .shadow(color: lime.opacity(0.25), radius: 12, y: 6)
            }
            .accessibilityLabel("Add plant")
        }
    }

    private var collectionSubtitle: String {
        let count = store.plants.count
        return count == 1
            ? AppLocalization.string("You’re raising 1 plant")
            : AppLocalization.string("You’re raising %lld plants", Int64(count))
    }

    @ViewBuilder
    private func gardenCard(for plant: Plant) -> some View {
        if gardenGridLayout == .fourColumns {
            CompactGardenPlantCard(
                plant: plant,
                panel: panel
            )
        } else {
            GardenPlantCard(
                plant: plant,
                panel: panel,
                lime: lime
            )
        }
    }

    private func gardenCardAccessibilityLabel(for plant: Plant) -> Text {
        var label = Text(plant.name)

        if plant.isDeceased {
            label = label + Text(verbatim: ", ") + Text("In memory")
        }

        guard gardenGridLayout == .twoColumns else { return label }

        label = label + Text(verbatim: ", ") + Text("Day \(plant.daysRaised)")
        let reminderStatus = WateringReminderText.cardStatus(
            for: plant,
            season: activeSeason
        ) ?? LocalizedStringKey("No reminder set")
        return label + Text(verbatim: ", ") + Text(reminderStatus)
    }

    private func locationHeader(_ section: PlantLocationSection) -> some View {
        HStack(spacing: 8) {
            Image(systemName: section.isUnassigned ? "mappin.slash" : "mappin.and.ellipse")
                .foregroundStyle(lime)

            Text(section.title)
                .font(.system(.headline, design: .serif, weight: .semibold))
                .foregroundStyle(.white)

            Spacer()

            Text("\(section.plants.count)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(.white.opacity(0.08), in: Capsule())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(locationSectionAccessibilityLabel(section))
    }

    private func locationSectionAccessibilityLabel(_ section: PlantLocationSection) -> String {
        if section.plants.count == 1 {
            return AppLocalization.string("%@, 1 plant", section.title)
        }
        return AppLocalization.string(
            "%@, %lld plants",
            section.title,
            Int64(section.plants.count)
        )
    }

    private func normalizedLocationKey(for location: String?) -> String? {
        guard let displayLocation = displayLocation(from: location) else { return nil }
        return displayLocation.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: AppLocalization.currentLocale
        )
    }

    private func displayLocation(from location: String?) -> String? {
        guard let location else { return nil }
        let value = location.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.55))
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search your plants")
                    .foregroundStyle(.white.opacity(0.55))
            )
                .foregroundStyle(.white)
                .tint(lime)
                .textInputAutocapitalization(.never)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.white.opacity(0.45))
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 15)
        .frame(height: 48)
        .background(panel, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
    }

    private var viewPicker: some View {
        HStack(spacing: 4) {
            ForEach(GardenViewMode.allCases) { mode in
                let isSelected = gardenView == mode

                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        gardenView = mode
                    }
                } label: {
                    ZStack {
                        if isSelected {
                            Capsule()
                                .fill(.white)
                                .matchedGeometryEffect(
                                    id: "garden-view-selection",
                                    in: gardenViewSelection
                                )
                        }

                        Label(mode.title, systemImage: mode.icon)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(isSelected ? forest : .white.opacity(0.72))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(3)
        .background(panel, in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Garden view")
    }

    private var noSearchResults: some View {
        VStack(spacing: 10) {
            Image(systemName: "leaf.circle")
                .font(.largeTitle)
                .foregroundStyle(lime)
            Text("No matching plants")
                .font(.system(.headline, design: .serif, weight: .semibold))
                .foregroundStyle(.white)
            Text("Try another name, species, or location.")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 46)
    }

    private var emptyLanding: some View {
        ZStack {
            forest.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    Label("MY GARDEN", systemImage: "leaf.fill")
                        .font(.caption.weight(.bold))
                        .tracking(2.2)
                        .foregroundStyle(lime)

                    ZStack {
                        LinearGradient(
                            colors: [panel.opacity(0.92), forest.opacity(0.96)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        Circle()
                            .fill(.white.opacity(0.08))
                            .frame(width: 190, height: 190)

                        gardenEmblem
                    }
                    .frame(height: 270)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(.white.opacity(0.12), lineWidth: 1)
                    }

                    Text("Start a garden\nof your own.")
                        .font(.system(size: 38, weight: .medium, design: .serif))
                        .foregroundStyle(.white)

                    Text("Add your first plant and keep its story growing through photos, notes, and care.")
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.68))

                    Button("Add a plant") { showingAddPlant = true }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(forest)
                        .padding(.horizontal, 18)
                        .frame(height: 50)
                        .background(lime, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 26)
                .padding(.top, 22)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
    }

    private var gardenEmblem: some View {
        AnimatedGardenEmblem(
            forest: forest,
            botanical: botanical,
            lime: lime,
            warmCard: warmCard
        )
    }
}

private struct PlantLocationSection: Identifiable {
    let id: String
    let title: String
    let plants: [Plant]
    let isUnassigned: Bool
}

private enum GardenGridLayout: String, CaseIterable, Identifiable {
    static let storageKey = "gardenGridLayout"

    case twoColumns
    case fourColumns

    var id: Self { self }

    var title: String {
        switch self {
        case .twoColumns: AppLocalization.string("Two columns")
        case .fourColumns: AppLocalization.string("Four columns")
        }
    }

    var icon: String {
        switch self {
        case .twoColumns: "square.grid.2x2.fill"
        case .fourColumns: "square.grid.3x3.fill"
        }
    }

    var columnCount: Int {
        switch self {
        case .twoColumns: 2
        case .fourColumns: 4
        }
    }

    var columnSpacing: CGFloat {
        switch self {
        case .twoColumns: 14
        case .fourColumns: 8
        }
    }

    var rowSpacing: CGFloat {
        switch self {
        case .twoColumns: 18
        case .fourColumns: 12
        }
    }
}

private struct AnimatedGardenEmblem: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    let forest: Color
    let botanical: Color
    let lime: Color
    let warmCard: Color

    var body: some View {
        ZStack {
            Ellipse()
                .fill(forest.opacity(0.14))
                .frame(width: 150, height: 24)
                .offset(y: 78)

            Capsule()
                .fill(botanical)
                .frame(width: 10, height: 112)
                .offset(y: 4)

            Image(systemName: "leaf.fill")
                .font(.system(size: 72, weight: .bold))
                .foregroundStyle(botanical)
                .rotationEffect(.degrees(isAnimating ? -33 : -42))
                .offset(x: -47, y: -30)
                .animation(
                    reduceMotion ? nil : .easeInOut(duration: 2.8).repeatForever(autoreverses: true),
                    value: isAnimating
                )

            Image(systemName: "leaf.fill")
                .font(.system(size: 66, weight: .bold))
                .foregroundStyle(botanical.opacity(0.9))
                .rotationEffect(.degrees(isAnimating ? 36 : 45))
                .offset(x: 46, y: -18)
                .animation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 3.2)
                            .repeatForever(autoreverses: true)
                            .delay(0.3),
                    value: isAnimating
                )

            Image(systemName: "leaf.fill")
                .font(.system(size: 68, weight: .bold))
                .foregroundStyle(botanical)
                .rotationEffect(.degrees(-5))
                .offset(x: 4, y: -61)

            Image(systemName: "leaf.fill")
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(lime.opacity(0.85))
                .rotationEffect(.degrees(isAnimating ? 52 : 62))
                .offset(x: 34, y: isAnimating ? -63 : -58)
                .animation(
                    reduceMotion
                        ? nil
                        : .easeInOut(duration: 2.5)
                            .repeatForever(autoreverses: true)
                            .delay(0.45),
                    value: isAnimating
                )

            GardenPotShape()
                .fill(
                    LinearGradient(
                        colors: [warmCard, Color(red: 0.87, green: 0.68, blue: 0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 116, height: 78)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(warmCard)
                        .frame(width: 126, height: 20)
                        .overlay {
                            Capsule()
                                .stroke(forest.opacity(0.12), lineWidth: 1)
                        }
                        .offset(y: -4)
                }
                .offset(y: 53)
        }
        .frame(width: 240, height: 220)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Animated illustration of a growing potted plant")
        .onAppear {
            isAnimating = !reduceMotion
        }
        .onChange(of: reduceMotion) { _, shouldReduceMotion in
            isAnimating = !shouldReduceMotion
        }
    }
}

private enum PlantSortDirection: String, CaseIterable, Identifiable {
    case ascending
    case descending

    var id: Self { self }

    var title: String {
        switch self {
        case .ascending: AppLocalization.string("Ascending")
        case .descending: AppLocalization.string("Descending")
        }
    }

    var icon: String {
        switch self {
        case .ascending: "arrow.up"
        case .descending: "arrow.down"
        }
    }
}

private enum PlantSortOption: String, CaseIterable, Identifiable {
    case name
    case acquiredDate
    case lastWatered
    case lastFertilized

    var id: Self { self }

    var title: String {
        switch self {
        case .name: AppLocalization.string("Plant name")
        case .acquiredDate: AppLocalization.string("Acquired date")
        case .lastWatered: AppLocalization.string("Last watered")
        case .lastFertilized: AppLocalization.string("Last fertilized")
        }
    }

    var icon: String {
        switch self {
        case .name: "textformat.abc"
        case .acquiredDate: "calendar.badge.clock"
        case .lastWatered: "drop.fill"
        case .lastFertilized: "leaf.fill"
        }
    }

    func precedes(_ left: Plant, _ right: Plant, direction: PlantSortDirection) -> Bool {
        switch self {
        case .name:
            return namePrecedes(left, right, direction: direction)
        case .acquiredDate:
            guard left.acquisitionDate == right.acquisitionDate else {
                return direction == .ascending
                    ? left.acquisitionDate < right.acquisitionDate
                    : left.acquisitionDate > right.acquisitionDate
            }
            return namePrecedes(left, right, direction: direction)
        case .lastWatered:
            return recentDatePrecedes(
                left.lastWatered,
                right.lastWatered,
                left: left,
                right: right,
                direction: direction
            )
        case .lastFertilized:
            return recentDatePrecedes(
                left.lastFertilized,
                right.lastFertilized,
                left: left,
                right: right,
                direction: direction
            )
        }
    }

    private func recentDatePrecedes(
        _ leftDate: Date?,
        _ rightDate: Date?,
        left: Plant,
        right: Plant,
        direction: PlantSortDirection
    ) -> Bool {
        switch (leftDate, rightDate) {
        case let (leftDate?, rightDate?) where leftDate != rightDate:
            return direction == .ascending ? leftDate < rightDate : leftDate > rightDate
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        default:
            return namePrecedes(left, right, direction: direction)
        }
    }

    private func namePrecedes(
        _ left: Plant,
        _ right: Plant,
        direction: PlantSortDirection
    ) -> Bool {
        let comparison = left.name.localizedStandardCompare(right.name)
        if comparison == .orderedSame {
            return direction == .ascending
                ? left.id.uuidString < right.id.uuidString
                : left.id.uuidString > right.id.uuidString
        }
        return direction == .ascending
            ? comparison == .orderedAscending
            : comparison == .orderedDescending
    }
}

private enum GardenViewMode: String, CaseIterable, Identifiable {
    case plants
    case calendar

    var id: Self { self }

    var title: String {
        switch self {
        case .plants: AppLocalization.string("Plants")
        case .calendar: AppLocalization.string("Calendar")
        }
    }

    var icon: String {
        switch self {
        case .plants: "square.grid.2x2.fill"
        case .calendar: "calendar"
        }
    }
}

private struct GardenCareCalendar<GardenHeader: View>: View {
    @EnvironmentObject private var store: PlantStore
    @EnvironmentObject private var appNavigation: AppNavigationStore
    @AppStorage(WateringSeason.storageKey) private var activeSeasonCode = WateringSeason.suggested().rawValue
    let gardenHeader: GardenHeader
    let forest: Color
    let panel: Color
    let lime: Color

    @State private var selectedMonth = Calendar.current.component(.month, from: .now)
    @State private var careFilter: GardenCareFilter = .all

    private let pruneColor = Color(red: 0.95, green: 0.62, blue: 0.25)
    private let waterBlue = Color(red: 0.22, green: 0.64, blue: 0.88)
    private let overdueRed = Color(red: 0.95, green: 0.36, blue: 0.32)
    private let monthColumns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)

    private var plants: [Plant] { store.plants }

    private var allScheduledPlants: [GardenCareSchedule] {
        plants.compactMap { plant in
            let shouldFertilize = plant.fertilizingMonths?.contains(selectedMonth) ?? false
            let shouldPrune = plant.pruningMonths?.contains(selectedMonth) ?? false
            let wateringStatus = selectedMonth == currentMonth
                ? wateringStatus(for: plant)
                : GardenWateringStatus.none
            guard shouldFertilize || shouldPrune || wateringStatus.needsWater else { return nil }
            return GardenCareSchedule(
                plant: plant,
                shouldFertilize: shouldFertilize,
                shouldPrune: shouldPrune,
                wateringStatus: wateringStatus
            )
        }
        .sorted { $0.plant.name.localizedCaseInsensitiveCompare($1.plant.name) == .orderedAscending }
    }

    private var scheduledPlants: [GardenCareSchedule] {
        allScheduledPlants.filter { careFilter.includes($0) }
    }

    private var scheduledLocationSections: [GardenCareLocationSection] {
        let grouped = Dictionary(grouping: scheduledPlants) { schedule in
            normalizedLocationKey(for: schedule.plant.location)
        }

        return grouped.map { key, schedules in
            GardenCareLocationSection(
                id: key.map { "location:\($0)" } ?? "unassigned",
                title: displayLocation(from: schedules.first?.plant.location)
                    ?? AppLocalization.string("No location"),
                schedules: schedules,
                isUnassigned: key == nil
            )
        }
        .sorted { left, right in
            if left.isUnassigned != right.isUnassigned {
                return !left.isUnassigned
            }
            return left.title.localizedStandardCompare(right.title) == .orderedAscending
        }
    }

    var body: some View {
        List {
            VStack(alignment: .leading, spacing: 22) {
                gardenHeader
                calendarControls
            }
            .listRowInsets(EdgeInsets(top: 14, leading: 18, bottom: 18, trailing: 18))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if scheduledPlants.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(lime)
                    Text(emptyStateTitle)
                        .font(.system(.headline, design: .serif, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(emptyStateMessage)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 34)
                .padding(.horizontal, 18)
                .background(panel, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .listRowInsets(EdgeInsets(top: 0, leading: 18, bottom: 6, trailing: 18))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(scheduledLocationSections) { section in
                    careLocationHeader(section)
                        .listRowInsets(EdgeInsets(top: 10, leading: 18, bottom: 6, trailing: 18))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                    ForEach(section.schedules) { schedule in
                        careRow(schedule)
                            .listRowInsets(EdgeInsets(top: 6, leading: 18, bottom: 6, trailing: 18))
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(forest.ignoresSafeArea())
        .contentMargins(.bottom, 30, for: .scrollContent)
        // Match the list's native controls to the dark garden background.
        .environment(\.colorScheme, .dark)
    }

    private var calendarControls: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Care calendar")
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(.white)
                Text("Choose a month for seasonal care. Watering shows plants due today or overdue.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.62))
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) {
                    calendarLegend(title: "Fertilize", color: lime)
                    calendarLegend(title: "Prune", color: pruneColor)
                    calendarLegend(title: "Due today", color: waterBlue)
                    calendarLegend(title: "Overdue", color: overdueRed)
                }
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing: 18) {
                        calendarLegend(title: "Fertilize", color: lime)
                        calendarLegend(title: "Prune", color: pruneColor)
                    }
                    HStack(spacing: 18) {
                        calendarLegend(title: "Due today", color: waterBlue)
                        calendarLegend(title: "Overdue", color: overdueRed)
                    }
                }
            }

            LazyVGrid(columns: monthColumns, spacing: 10) {
                ForEach(1...12, id: \.self) { month in
                    monthButton(month)
                }
            }

            HStack(alignment: .center) {
                Text(monthName(selectedMonth))
                    .font(.system(.title3, design: .serif, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Menu {
                    Picker("Filter care", selection: $careFilter) {
                        ForEach(GardenCareFilter.allCases) { filter in
                            Label(filter.title, systemImage: filter.icon)
                                .tag(filter)
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "line.3.horizontal.decrease")
                        Text(careFilter.title)
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(lime)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.09), in: Capsule())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
                .accessibilityLabel("Filter care")
                .accessibilityValue(careFilter.localizedTitle)

                Text(careCountText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.58))
                    .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.top, 4)
        }
    }

    private func careRow(_ schedule: GardenCareSchedule) -> some View {
        Button {
            appNavigation.gardenPath.append(schedule.id)
        } label: {
            GardenCarePlantRow(
                schedule: schedule,
                panel: panel,
                lime: lime,
                pruneColor: pruneColor,
                waterBlue: waterBlue,
                overdueRed: overdueRed
            )
            .contentShape(RoundedRectangle(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .leading) {
            waterAction(for: schedule.plant)
        }
        .swipeActions(edge: .trailing) {
            waterAction(for: schedule.plant)
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private func waterAction(for plant: Plant) -> some View {
        Button {
            store.water(plant)
        } label: {
            Label {
                Text("Water now")
                    .foregroundStyle(.white)
            } icon: {
                Image(systemName: "drop.fill")
            }
        }
        .tint(waterBlue)
    }

    private func careLocationHeader(_ section: GardenCareLocationSection) -> some View {
        HStack(spacing: 8) {
            Image(systemName: section.isUnassigned ? "mappin.slash" : "mappin.and.ellipse")
                .foregroundStyle(lime)

            Text(section.title)
                .font(.system(.headline, design: .serif, weight: .semibold))
                .foregroundStyle(.white)

            Spacer()

            Text("\(section.schedules.count)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(.white.opacity(0.08), in: Capsule())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(locationSectionAccessibilityLabel(section))
    }

    private func locationSectionAccessibilityLabel(
        _ section: GardenCareLocationSection
    ) -> String {
        if section.schedules.count == 1 {
            return AppLocalization.string("%@, 1 plant", section.title)
        }
        return AppLocalization.string(
            "%@, %lld plants",
            section.title,
            Int64(section.schedules.count)
        )
    }

    private func normalizedLocationKey(for location: String?) -> String? {
        guard let displayLocation = displayLocation(from: location) else { return nil }
        return displayLocation.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: AppLocalization.currentLocale
        )
    }

    private func displayLocation(from location: String?) -> String? {
        guard let location else { return nil }
        let value = location.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    private func monthButton(_ month: Int) -> some View {
        let isSelected = month == selectedMonth
        let isCurrentMonth = month == currentMonth
        let hasFertilizing = plants.contains {
            $0.fertilizingMonths?.contains(month) ?? false
        }
        let hasPruning = plants.contains {
            $0.pruningMonths?.contains(month) ?? false
        }
        let hasWateringDueToday = isCurrentMonth && plants.contains {
            wateringStatus(for: $0) == .dueToday
        }
        let hasOverdueWatering = isCurrentMonth && plants.contains {
            wateringStatus(for: $0) == .overdue
        }

        return Button {
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedMonth = month
            }
        } label: {
            VStack(spacing: 8) {
                Text(shortMonthName(month))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                HStack(spacing: 5) {
                    if hasFertilizing {
                        Circle().fill(isSelected ? forest : lime).frame(width: 7, height: 7)
                    }
                    if hasPruning {
                        Circle().fill(isSelected ? forest.opacity(0.68) : pruneColor).frame(width: 7, height: 7)
                    }
                    if hasWateringDueToday {
                        Circle().fill(isSelected ? forest.opacity(0.46) : waterBlue).frame(width: 7, height: 7)
                    }
                    if hasOverdueWatering {
                        Circle().fill(isSelected ? overdueRed.opacity(0.9) : overdueRed).frame(width: 7, height: 7)
                    }
                    if !hasFertilizing && !hasPruning && !hasWateringDueToday && !hasOverdueWatering {
                        Circle().fill(.clear).frame(width: 7, height: 7)
                    }
                }
            }
            .foregroundStyle(isSelected ? forest : .white)
            .frame(maxWidth: .infinity, minHeight: 62)
            .background(isSelected ? lime : panel, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay {
                if isCurrentMonth && !isSelected {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .stroke(lime.opacity(0.75), lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(monthName(month))
        .accessibilityValue(
            accessibilityValue(
                hasFertilizing: hasFertilizing,
                hasPruning: hasPruning,
                hasWateringDueToday: hasWateringDueToday,
                hasOverdueWatering: hasOverdueWatering
            )
        )
    }

    private func calendarLegend(title: LocalizedStringKey, color: Color) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))
        }
    }

    private var careCountText: String {
        let count = scheduledPlants.count
        return count == 1
            ? AppLocalization.string("1 plant")
            : AppLocalization.string("%lld plants", Int64(count))
    }

    private var emptyStateTitle: String {
        careFilter == .all
            ? AppLocalization.string("No care scheduled")
            : AppLocalization.string("No plants match this filter")
    }

    private var emptyStateMessage: String {
        careFilter == .all
            ? AppLocalization.string("Edit a plant to add care months or a watering reminder.")
            : AppLocalization.string("Try another care filter for this month.")
    }

    private func monthName(_ month: Int) -> String {
        localizedCalendar.monthSymbols[month - 1]
    }

    private func shortMonthName(_ month: Int) -> String {
        localizedCalendar.shortMonthSymbols[month - 1]
    }

    private var localizedCalendar: Calendar {
        var calendar = Calendar.current
        calendar.locale = AppLocalization.currentLocale
        return calendar
    }

    private var activeSeason: WateringSeason {
        WateringSeason(rawValue: activeSeasonCode) ?? .suggested()
    }

    private var currentMonth: Int {
        Calendar.current.component(.month, from: .now)
    }

    private func wateringStatus(for plant: Plant) -> GardenWateringStatus {
        guard let dueDate = plant.nextWateringReminderDate(season: activeSeason) else {
            return .none
        }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let dueDay = calendar.startOfDay(for: dueDate)
        if dueDay < today {
            return .overdue
        }
        if dueDay == today {
            return .dueToday
        }
        return .none
    }

    private func accessibilityValue(
        hasFertilizing: Bool,
        hasPruning: Bool,
        hasWateringDueToday: Bool,
        hasOverdueWatering: Bool
    ) -> String {
        var careTypes: [String] = []
        if hasFertilizing { careTypes.append(AppLocalization.string("Fertilize")) }
        if hasPruning { careTypes.append(AppLocalization.string("Prune")) }
        if hasWateringDueToday { careTypes.append(AppLocalization.string("Due today")) }
        if hasOverdueWatering { careTypes.append(AppLocalization.string("Overdue")) }
        return careTypes.isEmpty
            ? AppLocalization.string("No care scheduled")
            : ListFormatter.localizedString(byJoining: careTypes)
    }
}

private enum GardenCareFilter: String, CaseIterable, Identifiable {
    case all
    case fertilize
    case prune
    case wateringDue

    var id: Self { self }

    var title: LocalizedStringKey {
        switch self {
        case .all: "All care"
        case .fertilize: "Fertilize"
        case .prune: "Prune"
        case .wateringDue: "Water"
        }
    }

    var localizedTitle: String {
        switch self {
        case .all: AppLocalization.string("All care")
        case .fertilize: AppLocalization.string("Fertilize")
        case .prune: AppLocalization.string("Prune")
        case .wateringDue: AppLocalization.string("Water")
        }
    }

    var icon: String {
        switch self {
        case .all: "square.grid.2x2.fill"
        case .fertilize: "leaf.fill"
        case .prune: "scissors"
        case .wateringDue: "drop.fill"
        }
    }

    func includes(_ schedule: GardenCareSchedule) -> Bool {
        switch self {
        case .all: true
        case .fertilize: schedule.shouldFertilize
        case .prune: schedule.shouldPrune
        case .wateringDue: schedule.wateringStatus.needsWater
        }
    }
}

private struct GardenCareSchedule: Identifiable {
    let plant: Plant
    let shouldFertilize: Bool
    let shouldPrune: Bool
    let wateringStatus: GardenWateringStatus

    var id: UUID { plant.id }
}

private struct GardenCareLocationSection: Identifiable {
    let id: String
    let title: String
    let schedules: [GardenCareSchedule]
    let isUnassigned: Bool
}

private enum GardenWateringStatus: Equatable {
    case none
    case dueToday
    case overdue

    var needsWater: Bool {
        self != .none
    }
}

private struct GardenCarePlantRow: View {
    let schedule: GardenCareSchedule
    let panel: Color
    let lime: Color
    let pruneColor: Color
    let waterBlue: Color
    let overdueRed: Color

    var body: some View {
        HStack(spacing: 13) {
            PlantPhoto(photo: schedule.plant.gardenCardPhoto, cornerRadius: 14)
                .frame(width: 66, height: 66)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 9) {
                Text(schedule.plant.name)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    if schedule.shouldFertilize {
                        careIcon("Fertilize", icon: "leaf.fill", color: lime)
                    }
                    if schedule.shouldPrune {
                        careIcon("Prune", icon: "scissors", color: pruneColor)
                    }
                    if schedule.wateringStatus == .dueToday {
                        careIcon("Water today", icon: "drop.fill", color: waterBlue)
                    }
                    if schedule.wateringStatus == .overdue {
                        careIcon("Overdue", icon: "drop.fill", color: overdueRed)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white.opacity(0.38))
        }
        .padding(12)
        .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.07), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens plant details")
    }

    private func careIcon(_ title: LocalizedStringKey, icon: String, color: Color) -> some View {
        Image(systemName: icon)
            .font(.caption2.weight(.bold))
            .foregroundStyle(color)
            .frame(width: 30, height: 30)
            .background(color.opacity(0.13), in: Circle())
            .accessibilityLabel(title)
    }
}

private struct GardenPotShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.16, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.16, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY + 4)
        )
        path.closeSubpath()
        return path
    }
}

private struct GardenPlantCard: View {
    @AppStorage(WateringSeason.storageKey) private var activeSeasonCode = WateringSeason.suggested().rawValue
    let plant: Plant
    let panel: Color
    let lime: Color
    private let waterBlue = Color(red: 0.22, green: 0.64, blue: 0.88)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    PlantPhoto(photo: plant.gardenCardPhoto, cornerRadius: 0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .saturation(plant.isDeceased ? 0 : 1)
                        .contrast(plant.isDeceased ? 0.88 : 1)

                    if plant.isDeceased {
                        LinearGradient(
                            colors: [.black.opacity(0.08), .black.opacity(0.48)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
                .overlay(alignment: .topLeading) {
                    if plant.isDeceased {
                        Label("In memory", systemImage: "moon.stars.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(.black.opacity(0.56), in: Capsule())
                            .padding(10)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            VStack(alignment: .leading, spacing: 7) {
                Text(plant.name)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(.white.opacity(plant.isDeceased ? 0.78 : 1))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Image(systemName: "sun.max.fill")
                    Text("Day \(plant.daysRaised)")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(plant.isDeceased ? .white.opacity(0.52) : lime)

                Group {
                    if let reminderStatus = WateringReminderText.cardStatus(
                        for: plant,
                        season: activeSeason
                    ) {
                        reminderBadge(
                            reminderStatus,
                            icon: "bell.fill",
                            foreground: reminderAccent,
                            background: reminderAccent.opacity(0.16)
                        )
                    } else {
                        reminderBadge(
                            "No reminder set",
                            icon: "bell.slash",
                            foreground: .white.opacity(0.48),
                            background: .white.opacity(0.07)
                        )
                    }
                }

            }
            .padding(.horizontal, 12)
            .padding(.top, 11)
            .padding(.bottom, 13)
        }
        .padding(7)
        .background(
            plant.isDeceased ? Color(red: 0.19, green: 0.25, blue: 0.21) : panel,
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    .white.opacity(plant.isDeceased ? 0.18 : 0.07),
                    style: StrokeStyle(lineWidth: 1, dash: plant.isDeceased ? [5, 4] : [])
                )
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(plant.isDeceased ? "In memory" : "Growing")
        .accessibilityHint("Opens plant details")
    }

    private var activeSeason: WateringSeason {
        WateringSeason(rawValue: activeSeasonCode) ?? .suggested()
    }

    private var reminderAccent: Color {
        isWateringOverdue ? .orange : waterBlue
    }

    private var isWateringOverdue: Bool {
        guard let dueDate = plant.nextWateringReminderDate(season: activeSeason) else {
            return false
        }
        let calendar = Calendar.current
        return calendar.startOfDay(for: dueDate) < calendar.startOfDay(for: .now)
    }

    private func reminderBadge(
        _ title: LocalizedStringKey,
        icon: String,
        foreground: Color,
        background: Color
    ) -> some View {
        Label(title, systemImage: icon)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(background, in: Capsule())
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}

private struct CompactGardenPlantCard: View {
    let plant: Plant
    let panel: Color

    var body: some View {
        VStack(spacing: 7) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    PlantPhoto(photo: plant.gardenCardPhoto, cornerRadius: 0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .saturation(plant.isDeceased ? 0 : 1)
                        .contrast(plant.isDeceased ? 0.88 : 1)

                    if plant.isDeceased {
                        Color.black.opacity(0.24)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text(plant.name)
                .font(.system(.caption, design: .serif, weight: .semibold))
                .foregroundStyle(.white.opacity(plant.isDeceased ? 0.78 : 1))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 30, alignment: .top)
        }
        .padding(5)
        .background(
            plant.isDeceased ? Color(red: 0.19, green: 0.25, blue: 0.21) : panel,
            in: RoundedRectangle(cornerRadius: 15, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(
                    .white.opacity(plant.isDeceased ? 0.18 : 0.07),
                    style: StrokeStyle(lineWidth: 1, dash: plant.isDeceased ? [4, 3] : [])
                )
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(plant.isDeceased ? "In memory" : "Growing")
        .accessibilityHint("Opens plant details")
    }
}
