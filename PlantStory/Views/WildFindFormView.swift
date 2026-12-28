import PhotosUI
import SwiftUI

private enum WildFindFormAIAlert: Identifiable {
    case repeatRequest
    case error(String)

    var id: String {
        switch self {
        case .repeatRequest:
            return "repeat-request"
        case .error(let message):
            return "error-\(message)"
        }
    }
}

struct WildFindFormView: View {
    @EnvironmentObject private var store: WildFindStore
    @EnvironmentObject private var openAIKeyStore: OpenAIKeyStore
    @EnvironmentObject private var appNavigation: AppNavigationStore
    @Environment(\.aiFeaturesAvailable) private var aiFeaturesAvailable
    @Environment(\.dismiss) private var dismiss

    private let existingFind: WildFind?
    @State private var name: String
    @State private var otherName: String
    @State private var species: String
    @State private var notes: String
    @State private var discoveredDate: Date
    @State private var photos: [PlantPhotoAsset]
    @State private var photoDates: [Date]
    @State private var photoNotes: [String]
    @State private var photoLocations: [String]
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var isShowingCamera = false
    @State private var isLoadingPhotos = false
    @State private var isRequestingAISuggestion = false
    @State private var hasGeneratedAISuggestion = false
    @State private var aiSuggestion: WildFindAISuggestion?
    @State private var aiAlert: WildFindFormAIAlert?
    @State private var locationPicker: WildFindLocationPickerRequest?
    private let aiService = PlantAIService()

    init(find: WildFind? = nil) {
        existingFind = find
        let existingPhotos = find?.photos ?? []
        let savedDates = find?.photoDates ?? []
        let normalizedDates = existingPhotos.indices.map { index in
            savedDates.indices.contains(index) ? savedDates[index] : (find?.discoveredDate ?? .now)
        }
        let savedNotes = find?.photoNotes ?? []
        let normalizedNotes = existingPhotos.indices.map { index in
            savedNotes.indices.contains(index) ? savedNotes[index] : ""
        }
        let savedLocations = find?.photoLocations ?? []
        let normalizedLocations = existingPhotos.indices.map { index in
            if savedLocations.indices.contains(index) {
                return savedLocations[index]
            }
            return index == 0 ? (find?.location ?? "") : ""
        }

        _name = State(initialValue: find?.name ?? "")
        _otherName = State(initialValue: find?.otherName ?? "")
        _species = State(initialValue: find?.species ?? "")
        _notes = State(initialValue: find?.notes ?? "")
        _hasGeneratedAISuggestion = State(initialValue: find?.hasGeneratedAISuggestion ?? false)
        _discoveredDate = State(initialValue: find?.discoveredDate ?? .now)
        _photos = State(initialValue: existingPhotos)
        _photoDates = State(initialValue: normalizedDates)
        _photoNotes = State(initialValue: normalizedNotes)
        _photoLocations = State(initialValue: normalizedLocations)
    }

    var body: some View {
        Form {
            Section("Wild plant") {
                TextField("Name", text: $name)
                    .textInputAutocapitalization(.words)
                TextField("Other name (optional)", text: $otherName)
                    .textInputAutocapitalization(.words)
                TextField("Species (optional)", text: $species)
                    .textInputAutocapitalization(.words)
                DatePicker(
                    "Discovered",
                    selection: $discoveredDate,
                    in: ...Date.now,
                    displayedComponents: .date
                )
            }

            if aiFeaturesAvailable {
                Section {
                    if openAIKeyStore.hasAPIKey {
                        Button {
                            requestAISuggestionTapped()
                        } label: {
                            HStack {
                                Label(
                                    aiSuggestionButtonTitle,
                                    systemImage: "sparkles"
                                )
                                Spacer()
                                if isRequestingAISuggestion {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled(trimmedName.isEmpty || isRequestingAISuggestion)
                    } else {
                        Label("AI suggestions are off", systemImage: "lock.fill")
                            .foregroundStyle(.secondary)

                        Button {
                            openAISettings()
                        } label: {
                            Label("Add API key in Settings", systemImage: "gearshape.fill")
                        }
                    }
                } header: {
                    Text("AI assistant")
                } footer: {
                    if openAIKeyStore.hasAPIKey {
                        Text("AI can suggest a species, structured field guide, and taxonomy—not a care guide. Each request uses your OpenAI API credits, and you’ll review the result before applying it.")
                    } else {
                        Text("AI is optional. Add your own OpenAI API key in Settings to unlock Wild Find suggestions.")
                    }
                }
            }

            Section("Notes") {
                TextField("Appearance, habitat, or observations…", text: $notes, axis: .vertical)
                    .lineLimit(4...9)
            }

            Section {
                ForEach(photos.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .center, spacing: 12) {
                            PlantPhoto(photo: photos[index], cornerRadius: 12)
                                .frame(width: 82, height: 82)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Photo \(index + 1)")
                                    .font(.subheadline.weight(.semibold))
                                DatePicker(
                                    "Taken",
                                    selection: $photoDates[index],
                                    in: ...Date.now,
                                    displayedComponents: .date
                                )
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .fixedSize(horizontal: true, vertical: false)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            Button(role: .destructive) {
                                removePhoto(at: index)
                            } label: {
                                Image(systemName: "trash.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(width: 38, height: 38)
                                    .background(.red.opacity(0.1), in: Circle())
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Remove photo \(index + 1)")
                        }

                        HStack(spacing: 9) {
                            Image(systemName: "mappin.and.ellipse")
                                .foregroundStyle(.secondary)

                            TextField("Location for this sighting…", text: $photoLocations[index])
                                .textInputAutocapitalization(.words)

                            Button {
                                locationPicker = WildFindLocationPickerRequest(
                                    id: index,
                                    selection: photoLocations[index],
                                    options: locationOptions()
                                )
                            } label: {
                                Image(systemName: "chevron.down.circle.fill")
                                    .font(.title3)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Choose an existing location")
                            .accessibilityHint("Search locations from your wild finds")
                        }
                        .padding(.horizontal, 12)
                        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))

                        TextField("Add a note about this photo…", text: $photoNotes[index], axis: .vertical)
                            .lineLimit(1...3)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(.vertical, 6)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 12))
                }

                HStack(spacing: 10) {
                    PhotosPicker(
                        selection: $selectedItems,
                        maxSelectionCount: 8,
                        matching: .images,
                        preferredItemEncoding: .current
                    ) {
                        HStack(spacing: 4) {
                            Image(systemName: "photo.on.rectangle.angled")
                            Text(photoPickerTitle)
                        }
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(isLoadingPhotos)
                    .onChange(of: selectedItems) { _, items in
                        Task { await importPhotos(from: items) }
                    }

                    Button {
                        isShowingCamera = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "camera")
                            Text("Take Photo")
                        }
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(isLoadingPhotos || !CameraPhotoPicker.isAvailable)
                }
                .controlSize(.small)
            } header: {
                Text("Photos")
            } footer: {
                Text("Photo dates are filled from image metadata when available. Add a location and note for each separate sighting.")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(formTitle)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraPhotoPicker(isPresented: $isShowingCamera) { data in
                Task { await importCameraPhoto(from: data) }
            }
            .ignoresSafeArea()
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { save() }
                    .fontWeight(.semibold)
                    .disabled(trimmedName.isEmpty || isLoadingPhotos || isRequestingAISuggestion)
            }
        }
        .sheet(item: $locationPicker) { request in
            WildFindLocationPicker(request: request) { location in
                guard photoLocations.indices.contains(request.id) else { return }
                photoLocations[request.id] = location
            }
        }
        .sheet(item: $aiSuggestion) { suggestion in
            WildFindAISuggestionReviewView(suggestion: suggestion) {
                apply(suggestion)
            }
        }
        .alert(item: $aiAlert) { alert in
            switch alert {
            case .repeatRequest:
                return Alert(
                    title: Text("Generate another suggestion?"),
                    message: Text("This sends another request and uses additional OpenAI API credits. If the name and species have not changed, the new description will likely be similar."),
                    primaryButton: .default(Text("Generate Again")) {
                        Task { await requestAISuggestion() }
                    },
                    secondaryButton: .cancel()
                )
            case .error(let message):
                return Alert(
                    title: Text("AI suggestion unavailable"),
                    message: Text(message),
                    dismissButton: .cancel(Text("OK"))
                )
            }
        }
    }

    // Build a lightweight snapshot only when the picker opens, not for every photo row
    // or keystroke in the editor. Photos stay in the local store.
    private func locationOptions() -> [String] {
        var locations: [String: (name: String, date: Date)] = [:]

        func include(_ value: String, date: Date) {
            let name = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { return }
            let key = wildFindLocationKey(name)
            if let existing = locations[key], existing.date >= date { return }
            locations[key] = (name, date)
        }

        for find in store.finds where find.id != existingFind?.id {
            for index in find.photos.indices {
                include(find.locationForPhoto(at: index), date: find.dateForPhoto(at: index))
            }
            if find.photos.isEmpty, let location = find.location {
                include(location, date: find.discoveredDate)
            }
        }
        for index in photoLocations.indices {
            include(photoLocations[index], date: photoDates[index])
        }

        return locations.values.sorted {
            if $0.date != $1.date { return $0.date > $1.date }
            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }.map(\.name)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var formTitle: LocalizedStringKey {
        existingFind == nil ? "New wild find" : "Edit wild find"
    }

    private var aiSuggestionButtonTitle: LocalizedStringKey {
        hasGeneratedAISuggestion ? "Suggest again with AI" : "Suggest details with AI"
    }

    private var photoPickerTitle: LocalizedStringKey {
        isLoadingPhotos ? "Adding photos…" : "Photo Library"
    }

    private var normalizedOtherName: String? {
        let value = otherName.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    private var normalizedPhotoNotes: [String] {
        photoNotes.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    private var normalizedPhotoLocations: [String] {
        photoLocations.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    private func openAISettings() {
        dismiss()
        DispatchQueue.main.async {
            appNavigation.showSettings()
        }
    }

    private func requestAISuggestionTapped() {
        if hasGeneratedAISuggestion {
            aiAlert = .repeatRequest
        } else {
            Task { await requestAISuggestion() }
        }
    }

    private func removePhoto(at index: Int) {
        guard photos.indices.contains(index) else { return }
        photos.remove(at: index)
        if photoDates.indices.contains(index) { photoDates.remove(at: index) }
        if photoNotes.indices.contains(index) { photoNotes.remove(at: index) }
        if photoLocations.indices.contains(index) { photoLocations.remove(at: index) }
    }

    private func save() {
        if var find = existingFind {
            find.name = trimmedName
            find.otherName = normalizedOtherName
            find.species = species.trimmingCharacters(in: .whitespacesAndNewlines)
            find.notes = normalizedNotes
            find.location = nil
            find.hasGeneratedAISuggestion = hasGeneratedAISuggestion
            find.discoveredDate = discoveredDate
            find.photos = photos
            find.photoDates = photoDates
            find.photoNotes = normalizedPhotoNotes
            find.photoLocations = normalizedPhotoLocations
            store.update(find)
        } else {
            store.add(WildFind(
                name: trimmedName,
                otherName: normalizedOtherName,
                species: species.trimmingCharacters(in: .whitespacesAndNewlines),
                notes: normalizedNotes,
                hasGeneratedAISuggestion: hasGeneratedAISuggestion,
                discoveredDate: discoveredDate,
                photos: photos,
                photoDates: photoDates,
                photoNotes: normalizedPhotoNotes,
                photoLocations: normalizedPhotoLocations
            ))
        }
        dismiss()
    }

    @MainActor
    private func requestAISuggestion() async {
        guard !trimmedName.isEmpty else { return }
        guard let apiKey = openAIKeyStore.apiKey() else {
            aiAlert = .error(
                AppLocalization.string(
                    "Your API key is no longer available. Add it again from the Settings tab."
                )
            )
            return
        }

        isRequestingAISuggestion = true
        defer { isRequestingAISuggestion = false }

        do {
            let suggestion = try await aiService.suggestWildFindDetails(
                plantName: trimmedName,
                existingSpecies: species.trimmingCharacters(in: .whitespacesAndNewlines),
                apiKey: apiKey
            )
            hasGeneratedAISuggestion = true
            aiSuggestion = suggestion
        } catch {
            aiAlert = .error(error.localizedDescription)
        }
    }

    private func apply(_ suggestion: WildFindAISuggestion) {
        let suggestedSpecies = suggestion.scientificName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !suggestedSpecies.isEmpty {
            species = suggestedSpecies
        }

        let generatedNotes = formattedAISuggestion(suggestion)
        if !generatedNotes.isEmpty, !notes.localizedCaseInsensitiveContains(generatedNotes) {
            let hasExistingNotes = !notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let prefix = hasExistingNotes ? "\n\n────────────\n" : ""
            let sectionHeading = AppLocalization.string("AI generated notes below")
            notes += "\(prefix)\(sectionHeading)\n\n\(generatedNotes)"
        }
    }

    private func formattedAISuggestion(_ suggestion: WildFindAISuggestion) -> String {
        let fieldGuideFields = [
            (AppLocalization.string("Appearance"), suggestion.fieldGuide.appearance),
            (AppLocalization.string("Identifying features"), suggestion.fieldGuide.identifyingFeatures),
            (AppLocalization.string("Growth habit"), suggestion.fieldGuide.growthHabit),
            (AppLocalization.string("Flowers and fruit"), suggestion.fieldGuide.flowersAndFruit),
            (AppLocalization.string("Habitat"), suggestion.fieldGuide.habitat),
            (AppLocalization.string("Native range"), suggestion.fieldGuide.nativeRange),
            (AppLocalization.string("Lookalikes"), suggestion.fieldGuide.lookalikes)
        ]
        let taxonomyFields = [
            (AppLocalization.string("Major group"), suggestion.taxonomy.majorGroup),
            (AppLocalization.string("Order"), suggestion.taxonomy.order),
            (AppLocalization.string("Family"), suggestion.taxonomy.family),
            (AppLocalization.string("Genus"), suggestion.taxonomy.genus),
            (AppLocalization.string("Species"), suggestion.scientificName)
        ]

        let fieldGuide = formattedBulletSection(
            title: AppLocalization.string("Field guide"),
            fields: fieldGuideFields
        )
        let taxonomy = formattedBulletSection(
            title: AppLocalization.string("Taxonomy"),
            fields: taxonomyFields
        )
        return [taxonomy, fieldGuide].filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    private func formattedBulletSection(
        title: String,
        fields: [(String, String)]
    ) -> String {
        let lines = fields.compactMap { label, value -> String? in
            let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmedValue.isEmpty ? nil : "• \(label): \(trimmedValue)"
        }
        guard !lines.isEmpty else { return "" }
        return "\(title)\n\(lines.joined(separator: "\n"))"
    }

    @MainActor
    private func importPhotos(from items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        isLoadingPhotos = true
        defer {
            isLoadingPhotos = false
            selectedItems = []
        }

        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let resized = await PhotoFileStore.resizedJPEG(
                    from: data,
                    maxPixelSize: 1_800,
                    compressionQuality: 0.82
                  ) else { continue }
            let creationDate = PhotoMetadata.creationDate(from: data) ?? .now
            photos.append(PlantPhotoAsset(data: resized))
            photoDates.append(min(creationDate, .now))
            photoNotes.append("")
            photoLocations.append("")
        }
    }

    @MainActor
    private func importCameraPhoto(from data: Data) async {
        isLoadingPhotos = true
        defer { isLoadingPhotos = false }

        guard let resized = await PhotoFileStore.resizedJPEG(
            from: data,
            maxPixelSize: 1_800,
            compressionQuality: 0.82
        ) else { return }
        photos.append(PlantPhotoAsset(data: resized))
        photoDates.append(.now)
        photoNotes.append("")
        photoLocations.append("")
    }

    private var normalizedNotes: String? {
        let value = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

}

private struct WildFindAISuggestionReviewView: View {
    let suggestion: WildFindAISuggestion
    let onApply: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Suggested identity") {
                    suggestionRow("Species", value: suggestion.scientificName)
                }

                if suggestion.taxonomy.hasContent {
                    Section("Taxonomy") {
                        suggestionRow("Major group", value: suggestion.taxonomy.majorGroup)
                        suggestionRow("Order", value: suggestion.taxonomy.order)
                        suggestionRow("Family", value: suggestion.taxonomy.family)
                        suggestionRow("Genus", value: suggestion.taxonomy.genus)
                    }
                }

                if suggestion.fieldGuide.hasContent {
                    Section("Field guide") {
                        fieldGuideRow("Appearance", value: suggestion.fieldGuide.appearance)
                        fieldGuideRow("Identifying features", value: suggestion.fieldGuide.identifyingFeatures)
                        fieldGuideRow("Growth habit", value: suggestion.fieldGuide.growthHabit)
                        fieldGuideRow("Flowers and fruit", value: suggestion.fieldGuide.flowersAndFruit)
                        fieldGuideRow("Habitat", value: suggestion.fieldGuide.habitat)
                        fieldGuideRow("Native range", value: suggestion.fieldGuide.nativeRange)
                        fieldGuideRow("Lookalikes", value: suggestion.fieldGuide.lookalikes)
                    }
                }

                Section {
                    HStack {
                        Text("Confidence")
                        Spacer()
                        Text(suggestion.confidence, format: .percent.precision(.fractionLength(0)))
                            .foregroundStyle(.secondary)
                    }
                    if !suggestion.caveat.isEmpty {
                        Text(suggestion.caveat)
                            .foregroundStyle(.secondary)
                    }
                } footer: {
                    Text("AI can confuse plants with similar common names. No photo was analyzed, so review the species, taxonomy, and field guide before applying them.")
                }
            }
            .navigationTitle("Review suggestion")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }

    @ViewBuilder
    private func suggestionRow(_ title: LocalizedStringKey, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer(minLength: 16)
            Group {
                if value.isEmpty {
                    Text("Not suggested")
                } else {
                    Text(value)
                }
            }
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.trailing)
        }
    }

    @ViewBuilder
    private func fieldGuideRow(_ title: LocalizedStringKey, value: String) -> some View {
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedValue.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(trimmedValue)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 2)
        }
    }
}

private func wildFindLocationKey(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines)
        .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
}

private struct WildFindLocationPickerRequest: Identifiable {
    let id: Int
    let selection: String
    let options: [String]
}

private struct WildFindLocationPicker: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    let request: WildFindLocationPickerRequest
    let onSelect: (String) -> Void

    private var matchingLocations: [String] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? request.options : request.options.filter {
            $0.localizedStandardContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if !request.selection.isEmpty {
                    Button {
                        select("")
                    } label: {
                        HStack {
                            Text("Clear location")
                                .font(.body)
                                .foregroundStyle(Color.primary)
                            Spacer()
                            Image(systemName: "xmark")
                                .frame(width: 24)
                                .accessibilityHidden(true)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                }
                Section {
                    ForEach(matchingLocations, id: \.self) { location in
                        Button {
                            select(location)
                        } label: {
                            HStack {
                                Text(verbatim: location)
                                    .font(.body)
                                    .foregroundStyle(Color.primary)
                                Spacer()
                                if wildFindLocationKey(location) == wildFindLocationKey(request.selection) {
                                    Image(systemName: "checkmark")
                                        .frame(width: 24)
                                        .accessibilityHidden(true)
                                }
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                        .accessibilityAddTraits(
                            wildFindLocationKey(location) == wildFindLocationKey(request.selection)
                                ? .isSelected : []
                        )
                    }
                    if matchingLocations.isEmpty {
                        Text("No saved locations found. Enter a new location in the sighting’s location field.")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Locations · most recent first")
                }
            }
            .navigationTitle("Choose a location")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("Search locations")
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func select(_ location: String) {
        onSelect(location)
        dismiss()
    }
}
