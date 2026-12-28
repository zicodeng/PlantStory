import SwiftUI

func savedLocationKey(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines)
        .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
}

struct LocationPickerRequest: Identifiable {
    let id: Int
    let selection: String
    let options: [String]
    var mostRecentFirst = false
}

struct LocationPicker: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    let request: LocationPickerRequest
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
                                if savedLocationKey(location) == savedLocationKey(request.selection) {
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
                            savedLocationKey(location) == savedLocationKey(request.selection)
                                ? .isSelected : []
                        )
                    }
                    if matchingLocations.isEmpty {
                        Text("No saved locations found. Enter a new location in the location field.")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    if request.mostRecentFirst {
                        Text("Locations · most recent first")
                    } else {
                        Text("Saved locations")
                    }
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
