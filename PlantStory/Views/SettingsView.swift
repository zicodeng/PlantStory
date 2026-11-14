import SwiftUI
import StoreKit
import UniformTypeIdentifiers
import UserNotifications

struct SettingsView: View {
    @AppStorage(AppLanguage.storageKey) private var appLanguageCode = AppLanguage.english.rawValue
    @ObservedObject var updateChecker: AppUpdateChecker
    @EnvironmentObject private var openAIKeyStore: OpenAIKeyStore
    @EnvironmentObject private var plantStore: PlantStore
    @Environment(\.aiFeaturesAvailable) private var aiFeaturesAvailable
    @Environment(\.scenePhase) private var scenePhase
    @State private var notificationAuthorizationStatus: UNAuthorizationStatus = .notDetermined

    private let forest = Color(red: 0.035, green: 0.20, blue: 0.105)
    private let panel = Color(red: 0.105, green: 0.31, blue: 0.19)
    private let lime = Color(red: 0.36, green: 0.82, blue: 0.12)
    private let aiViolet = Color(red: 0.49, green: 0.31, blue: 0.86)
    private let waterBlue = Color(red: 0.22, green: 0.64, blue: 0.88)
    private let storageTeal = Color(red: 0.06, green: 0.56, blue: 0.48)
    private let reviewOrange = Color(red: 0.88, green: 0.42, blue: 0.08)
    private let feedbackBlue = Color(red: 0.16, green: 0.48, blue: 0.86)
    private let reviewURL = URL(string: "https://apps.apple.com/app/id6807261183?action=write-review")!
    private let githubFeedbackURL = URL(string: "https://github.com/zicodeng/PlantStory/issues")!

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    }

    private var latestAppStoreVersion: String {
        updateChecker.latestAppStoreVersion ?? "—"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                forest.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Settings")
                                .font(.system(size: 36, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)
                            Text("Manage optional features and privacy.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.68))
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("LANGUAGE")
                                .font(.caption.weight(.bold))
                                .tracking(1.8)
                                .foregroundStyle(lime)

                            HStack(spacing: 14) {
                                Image(systemName: "globe")
                                    .font(.title3.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 46, height: 46)
                                    .background(Color.indigo, in: Circle())

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("App Language")
                                        .font(.system(.headline, design: .serif, weight: .semibold))
                                        .foregroundStyle(.white)
                                    Text("Changes apply immediately across PlantStory.")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.65))
                                }

                                Spacer(minLength: 8)

                                Picker("App Language", selection: $appLanguageCode) {
                                    ForEach(AppLanguage.allCases) { language in
                                        Text(language.nativeName)
                                            .tag(language.rawValue)
                                    }
                                }
                                .labelsHidden()
                                .pickerStyle(.menu)
                                .tint(lime)
                                .accessibilityLabel("App Language")
                            }
                            .padding(16)
                            .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(.white.opacity(0.08), lineWidth: 1)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("FEATURES")
                                .font(.caption.weight(.bold))
                                .tracking(1.8)
                                .foregroundStyle(lime)

                            VStack(spacing: 0) {
                                if aiFeaturesAvailable {
                                    NavigationLink {
                                        OpenAIKeyView()
                                            .toolbar(.visible, for: .navigationBar)
                                    } label: {
                                        settingsFeatureRow(
                                            icon: "sparkles",
                                            iconColor: aiViolet,
                                            title: "AI Assistant",
                                            description: aiStatus
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint("Configure your OpenAI API key")

                                    Divider()
                                        .overlay(.white.opacity(0.1))
                                        .padding(.leading, 76)
                                }

                                NavigationLink {
                                    WateringRemindersSettingsView()
                                        .toolbar(.visible, for: .navigationBar)
                                } label: {
                                    settingsFeatureRow(
                                        icon: "bell.fill",
                                        iconColor: waterBlue,
                                        title: "Watering Reminders",
                                        description: wateringReminderStatus
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Manage watering reminder notifications")

                                Divider()
                                    .overlay(.white.opacity(0.1))
                                    .padding(.leading, 76)

                                NavigationLink {
                                    VacationModeView()
                                        .toolbar(.visible, for: .navigationBar)
                                } label: {
                                    settingsFeatureRow(
                                        icon: "suitcase.fill",
                                        iconColor: storageTeal,
                                        title: "Vacation Mode",
                                        description: AppLocalization.string("Preview watering due before or during a trip")
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                            .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(.white.opacity(0.08), lineWidth: 1)
                            }

                            Text("Watering reminders are optional and scheduled only on this iPhone.")
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.55))
                                .padding(.horizontal, 4)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("DATA & PRIVACY")
                                .font(.caption.weight(.bold))
                                .tracking(1.8)
                                .foregroundStyle(lime)

                            NavigationLink {
                                StorageInfoView()
                                    .toolbar(.visible, for: .navigationBar)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "externaldrive.fill")
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 46, height: 46)
                                        .background(storageTeal, in: Circle())

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Storage & Data")
                                            .font(.system(.headline, design: .serif, weight: .semibold))
                                            .foregroundStyle(.white)
                                        Text("Local-first · Manual backup options")
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.65))
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white.opacity(0.42))
                                }
                                .padding(16)
                                .contentShape(Rectangle())
                                .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(.white.opacity(0.08), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Explains local storage, privacy, and moving PlantStory to another iPhone")
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("FEEDBACK")
                                .font(.caption.weight(.bold))
                                .tracking(1.8)
                                .foregroundStyle(lime)

                            VStack(spacing: 0) {
                                Link(destination: reviewURL) {
                                    feedbackRow(
                                        icon: "star.fill",
                                        iconColor: reviewOrange,
                                        title: "Review PlantStory",
                                        description: "Share a rating or a short App Store review.",
                                        trailingIcon: "chevron.right"
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Opens PlantStory's App Store review page")

                                Divider()
                                    .overlay(.white.opacity(0.1))
                                    .padding(.leading, 76)

                                Link(destination: githubFeedbackURL) {
                                    feedbackRow(
                                        icon: "exclamationmark.bubble.fill",
                                        iconColor: feedbackBlue,
                                        title: "Comment on GitHub",
                                        description: "Report a bug, suggest an idea, or join the discussion.",
                                        trailingIcon: "arrow.up.right"
                                    )
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Opens the PlantStory GitHub issues page in your browser")
                            }
                            .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(.white.opacity(0.08), lineWidth: 1)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            Text("ABOUT")
                                .font(.caption.weight(.bold))
                                .tracking(1.8)
                                .foregroundStyle(lime)

                            NavigationLink {
                                CreditsView()
                                    .toolbar(.visible, for: .navigationBar)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: "heart.fill")
                                        .font(.title3.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .frame(width: 46, height: 46)
                                        .background(Color.pink, in: Circle())

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Credits & Contributors")
                                            .font(.system(.headline, design: .serif, weight: .semibold))
                                            .foregroundStyle(.white)
                                        Text("Vibe-coded with love by Zico")
                                            .font(.subheadline)
                                            .foregroundStyle(.white.opacity(0.65))
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.white.opacity(0.42))
                                }
                                .padding(16)
                                .contentShape(Rectangle())
                                .background(panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .stroke(.white.opacity(0.08), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("View app credits and open-source information")

                            VStack(spacing: 4) {
                                Text(AppLocalization.string("App Version %@", appVersion))
                                    .foregroundStyle(.white.opacity(0.55))

                                if let updateURL = updateChecker.availableAppStoreUpdateURL {
                                    Link(destination: updateURL) {
                                        HStack(spacing: 4) {
                                            Text(
                                                AppLocalization.string(
                                                    "Latest available version %@",
                                                    latestAppStoreVersion
                                                )
                                            )
                                            Image(systemName: "arrow.up.right.square")
                                        }
                                        .fontWeight(.semibold)
                                        .foregroundStyle(lime)
                                    }
                                    .accessibilityHint("Opens the App Store to update PlantStory")
                                } else {
                                    Text(
                                        AppLocalization.string(
                                            "Latest available version %@",
                                            latestAppStoreVersion
                                        )
                                    )
                                    .foregroundStyle(.white.opacity(0.55))
                                }
                            }
                            .font(.footnote)
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                    .padding(.bottom, 36)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .task {
            async let notificationRefresh: Void = refreshNotificationAuthorizationStatus()
            async let versionRefresh: Void = updateChecker.refreshLatestVersion()
            _ = await (notificationRefresh, versionRefresh)
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await refreshNotificationAuthorizationStatus() }
        }
    }

    private var aiStatus: String {
        if let keyPreview = openAIKeyStore.keyPreview {
            return AppLocalization.string("On · Key %@", keyPreview)
        }
        return AppLocalization.string("Off · Add your own API key")
    }

    private var wateringReminderStatus: String {
        if notificationAuthorizationStatus == .denied {
            return AppLocalization.string("Notifications disabled")
        }
        let count = plantStore.plants.filter {
            $0.wateringReminder != nil && !$0.isDeceased
        }.count
        if count == 0 {
            return AppLocalization.string("No active reminders")
        }
        if count == 1 {
            return AppLocalization.string("1 active reminder")
        }
        return AppLocalization.string("%lld active reminders", Int64(count))
    }

    @MainActor
    private func refreshNotificationAuthorizationStatus() async {
        notificationAuthorizationStatus = await WateringReminderService.shared.authorizationStatus()
    }

    private func settingsFeatureRow(
        icon: String,
        iconColor: Color,
        title: LocalizedStringKey,
        description: String
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(iconColor, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(.white)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.65))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.42))
        }
        .padding(16)
        .contentShape(Rectangle())
    }

    private func feedbackRow(
        icon: String,
        iconColor: Color,
        title: LocalizedStringKey,
        description: LocalizedStringKey,
        trailingIcon: String
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.headline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(iconColor, in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(.headline, design: .serif, weight: .semibold))
                    .foregroundStyle(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: trailingIcon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white.opacity(0.42))
        }
        .padding(16)
        .contentShape(Rectangle())
    }
}

private struct PlantStoryBackupArchive: Codable {
    static let currentFormatVersion = 1

    let formatVersion: Int
    let createdAt: Date
    let plants: [Plant]
    let wildFinds: [WildFind]

    init(createdAt: Date = .now, plants: [Plant], wildFinds: [WildFind]) {
        formatVersion = Self.currentFormatVersion
        self.createdAt = createdAt
        self.plants = plants
        self.wildFinds = wildFinds
    }

    func encoded() throws -> Data {
        var portablePlants = plants
        for index in portablePlants.indices {
            portablePlants[index].photos = try portablePlants[index].photos.map { photo in
                guard let data = photo.loadData() else {
                    throw PlantStoryBackupError.unreadableFile
                }
                return PlantPhotoAsset(data: data)
            }
        }

        var portableWildFinds = wildFinds
        for index in portableWildFinds.indices {
            portableWildFinds[index].photos = try portableWildFinds[index].photos.map { photo in
                guard let data = photo.loadData() else {
                    throw PlantStoryBackupError.unreadableFile
                }
                return PlantPhotoAsset(data: data)
            }
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(PlantStoryBackupArchive(
            createdAt: createdAt,
            plants: portablePlants,
            wildFinds: portableWildFinds
        ))
    }

    static func decode(from data: Data) throws -> Self {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let archive = try decoder.decode(Self.self, from: data)
        guard archive.formatVersion == currentFormatVersion else {
            throw PlantStoryBackupError.unsupportedVersion(archive.formatVersion)
        }
        return archive
    }
}

private struct PlantStoryBackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }

    var archive: PlantStoryBackupArchive

    init(archive: PlantStoryBackupArchive = PlantStoryBackupArchive(plants: [], wildFinds: [])) {
        self.archive = archive
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw PlantStoryBackupError.unreadableFile
        }
        archive = try PlantStoryBackupArchive.decode(from: data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: try archive.encoded())
    }
}

private enum PlantStoryBackupError: LocalizedError {
    case unreadableFile
    case unsupportedVersion(Int)

    var errorDescription: String? {
        switch self {
        case .unreadableFile:
            AppLocalization.string("The selected file could not be read.")
        case let .unsupportedVersion(version):
            AppLocalization.string(
                "This backup uses unsupported format version %lld. Update PlantStory and try again.",
                Int64(version)
            )
        }
    }
}

private struct BackupNotice: Identifiable {
    let id = UUID()
    let title: String
    let message: String
}

private struct StorageInfoView: View {
    @EnvironmentObject private var plantStore: PlantStore
    @EnvironmentObject private var wildFindStore: WildFindStore
    @EnvironmentObject private var photoStorageMigration: PhotoStorageMigrationController
    @Environment(\.aiFeaturesAvailable) private var aiFeaturesAvailable

    @State private var exportDocument = PlantStoryBackupDocument()
    @State private var isExportingBackup = false
    @State private var isImportingBackup = false
    @State private var pendingBackup: PlantStoryBackupArchive?
    @State private var isConfirmingRestore = false
    @State private var backupNotice: BackupNotice?

    private let transferGuideURL = URL(string: "https://support.apple.com/119967")!

    var body: some View {
        Form {
            Section {
                Label {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Your garden stays on this iPhone")
                            .font(.headline)
                        Text("PlantStory uses no account, cloud database, or live cloud sync. Backups leave this iPhone only when you choose an export or GitHub backup.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "iphone.gen3")
                        .foregroundStyle(.teal)
                }
            }

            Section {
                storageRow(
                    icon: "leaf.fill",
                    title: "My Garden",
                    detail: "Library/Application Support/PlantStory/plants.json",
                    usesMonospacedDetail: true
                )

                storageRow(
                    icon: "camera.macro",
                    title: "Wild Finds",
                    detail: "Library/Application Support/PlantStory/wild-finds.json",
                    usesMonospacedDetail: true
                )

                storageRow(
                    icon: "photo.on.rectangle.angled",
                    title: "Photos",
                    detail: "Photos are stored as separate files inside PlantStory’s private app container. Dates and notes stay with your plant records."
                )

                if aiFeaturesAvailable {
                    storageRow(
                        icon: "key.fill",
                        title: "OpenAI API key",
                        detail: "Stored separately in the iOS Keychain and restricted to this device."
                    )
                }
            } header: {
                Text("Where your data is stored")
            } footer: {
                Text("These locations are inside PlantStory’s private app container and are not visible in the Files app.")
            }

            if photoStorageMigration.shouldShowInSettings {
                Section {
                    photoStorageMigrationStatus
                } header: {
                    Text("Photo Storage")
                } footer: {
                    Text("Optimization stays on this iPhone. Your photos remain available throughout the process, and existing backups stay compatible.")
                }
            }

            #if DEBUG
            Section {
                Button {
                    prepareLegacyPhotoMigrationTest()
                } label: {
                    Label(
                        "Recreate Legacy Photo Storage",
                        systemImage: "hammer.fill"
                    )
                }
                .disabled(!photoStorageMigration.canPrepareLegacyTest)
            } header: {
                Text("Migration Testing")
            } footer: {
                Text("Debug only. Rewrites local photo references into the pre-1.10 format without deleting photos. The migration stays paused so you can test it above.")
            }
            #endif

            Section("Cloud & network use") {
                storageRow(
                    icon: "icloud.slash.fill",
                    title: "No automatic cloud storage",
                    detail: "Your plants, wild finds, photos, notes, and care history are never uploaded automatically. Manual GitHub backup is optional and sends a backup only to the private repository you configure."
                )

                if aiFeaturesAvailable {
                    storageRow(
                        icon: "sparkles",
                        title: "Optional AI exception",
                        detail: "Only when you tap Suggest with AI, limited text such as the plant name, existing species, and region when relevant is sent directly to OpenAI. Photos and plant history are not sent."
                    )
                }
            }

            Section {
                NavigationLink {
                    GitHubBackupView()
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("GitHub Backup")
                                .font(.subheadline.weight(.semibold))
                            Text("Advanced · Manual private-repository backup")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "externaldrive.badge.icloud")
                            .foregroundStyle(.teal)
                    }
                }
            } header: {
                Text("Optional cloud backup")
            } footer: {
                Text("For GitHub users who want to manage their own remote backup. PlantStory never uploads in the background.")
            }

            Section {
                Button {
                    prepareBackup()
                } label: {
                    Label("Export Backup", systemImage: "square.and.arrow.up")
                }

                Button {
                    isImportingBackup = true
                } label: {
                    Label("Restore from Backup", systemImage: "square.and.arrow.down")
                }

                LabeledContent("Current collection") {
                    Text(collectionSummary)
                        .foregroundStyle(.secondary)
                }
            } header: {
                Text("Manual backup & restore")
            } footer: {
                if aiFeaturesAvailable {
                    Text("The JSON backup includes My Garden, Wild Finds, photos, notes, timelines, and care history. It does not include your OpenAI API key or StoreKit purchase history. Restoring replaces the current local collection.")
                } else {
                    Text("The JSON backup includes My Garden, Wild Finds, photos, notes, timelines, and care history. Restoring replaces the current local collection.")
                }
            }

            Section {
                migrationStep(
                    number: 1,
                    title: "Create a PlantStory backup",
                    detail: "Export a manual backup above and save it somewhere you can open on the new iPhone."
                )

                migrationStep(
                    number: 2,
                    title: "Restore on the new iPhone",
                    detail: "Install PlantStory, open Storage & Data, and choose Restore from Backup. Apple Quick Start or a full device backup also works."
                )

                if aiFeaturesAvailable {
                    migrationStep(
                        number: 3,
                        title: "Re-enter your API key",
                        detail: "The device-only Keychain item intentionally does not migrate. Add the key again under AI Suggestions if you still want that feature."
                    )
                }

                Link("View Apple’s transfer instructions", destination: transferGuideURL)
                    .font(.subheadline.weight(.medium))
            } header: {
                Text("Move to another iPhone")
            } footer: {
                Text("Do not erase or delete the app from your old iPhone until you confirm your plants and photos appear on the new one.")
            }

            Section("Deleting the app") {
                Text("Deleting PlantStory removes its local plant files from that iPhone. Reinstalling the app by itself does not restore them; restore from a suitable device backup when available.")
                    .font(.subheadline)
            }
        }
        .navigationTitle("Storage & Data")
        .navigationBarTitleDisplayMode(.inline)
        .fileExporter(
            isPresented: $isExportingBackup,
            document: exportDocument,
            contentType: .json,
            defaultFilename: backupFilename
        ) { result in
            switch result {
            case .success:
                backupNotice = BackupNotice(
                    title: AppLocalization.string("Backup saved"),
                    message: AppLocalization.string(
                        "Keep this file somewhere safe. You can restore it from Storage & Data on another iPhone."
                    )
                )
            case let .failure(error):
                presentBackupError(error)
            }
        }
        .fileImporter(
            isPresented: $isImportingBackup,
            allowedContentTypes: [.json]
        ) { result in
            do {
                let url = try result.get()
                let hasSecurityAccess = url.startAccessingSecurityScopedResource()
                defer {
                    if hasSecurityAccess {
                        url.stopAccessingSecurityScopedResource()
                    }
                }

                let data = try Data(contentsOf: url)
                pendingBackup = try PlantStoryBackupArchive.decode(from: data)
                isConfirmingRestore = true
            } catch {
                presentBackupError(error)
            }
        }
        .alert(
            "Replace local PlantStory data?",
            isPresented: $isConfirmingRestore,
            presenting: pendingBackup
        ) { backup in
            Button("Restore", role: .destructive) {
                restore(backup)
            }
            Button("Cancel", role: .cancel) {}
        } message: { backup in
            Text(
                "Backup from \(AppLocalization.dateString(backup.createdAt, dateStyle: .medium, timeStyle: .short)) with \(itemSummary(for: backup)). Your current plants and Wild Finds will be replaced."
            )
        }
        .alert(item: $backupNotice) { notice in
            Alert(
                title: Text(notice.title),
                message: Text(notice.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private var collectionSummary: String {
        AppLocalization.string(
            "%lld plants · %lld wild finds",
            Int64(plantStore.plants.count),
            Int64(wildFindStore.finds.count)
        )
    }

    #if DEBUG
    private func prepareLegacyPhotoMigrationTest() {
        do {
            let count = try photoStorageMigration.prepareLegacyTest()
            if count > 0 {
                backupNotice = BackupNotice(
                    title: AppLocalization.string("Migration test ready"),
                    message: AppLocalization.string(
                        "%lld photos now use legacy storage. Use Resume Optimization above to test the migration.",
                        Int64(count)
                    )
                )
            } else {
                backupNotice = BackupNotice(
                    title: AppLocalization.string("No photos to prepare"),
                    message: AppLocalization.string(
                        "Add at least one photo, then try preparing the migration test again."
                    )
                )
            }
        } catch {
            backupNotice = BackupNotice(
                title: AppLocalization.string("Migration test couldn’t be prepared"),
                message: error.localizedDescription
            )
        }
    }
    #endif

    @ViewBuilder
    private var photoStorageMigrationStatus: some View {
        switch photoStorageMigration.status {
        case .checking, .notNeeded:
            EmptyView()
        case let .ready(completed, total):
            photoStorageProgress(
                title: "Optimize Photo Storage",
                detail: AppLocalization.string(
                    "PlantStory can reduce memory use by moving %lld photos into separate private files.",
                    Int64(total)
                ),
                completed: completed,
                total: total
            )
            Button("Optimize Now") {
                photoStorageMigration.startOrResume()
            }
        case let .optimizing(completed, total):
            photoStorageProgress(
                title: "Optimizing photos…",
                detail: AppLocalization.string(
                    "%lld of %lld photos complete",
                    Int64(completed),
                    Int64(total)
                ),
                completed: completed,
                total: total
            )
            Button("Pause") {
                photoStorageMigration.pause()
            }
        case let .paused(completed, total):
            photoStorageProgress(
                title: "Photo optimization is paused.",
                detail: AppLocalization.string(
                    "%lld of %lld photos complete",
                    Int64(completed),
                    Int64(total)
                ),
                completed: completed,
                total: total
            )
            Button("Resume Optimization") {
                photoStorageMigration.startOrResume()
            }
        case let .lowStorage(required, _):
            Label {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Not enough free storage to optimize photos.")
                        .font(.subheadline.weight(.semibold))
                    Text(
                        AppLocalization.string(
                            "About %@ of additional free space is needed.",
                            ByteCountFormatter.string(
                                fromByteCount: required,
                                countStyle: .file
                            )
                        )
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "internaldrive.fill")
                    .foregroundStyle(.orange)
            }
            Button("Try Again") {
                photoStorageMigration.startOrResume()
            }
        case .failed:
            Label(
                "Photo optimization couldn’t be completed. Try again.",
                systemImage: "exclamationmark.triangle.fill"
            )
                .foregroundStyle(.orange)
            Button("Try Again") {
                photoStorageMigration.startOrResume()
            }
        case let .complete(total):
            Label {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Photo storage is optimized.")
                        .font(.subheadline.weight(.semibold))
                    Text(
                        AppLocalization.string(
                            "%lld photos are stored as separate private files.",
                            Int64(total)
                        )
                    )
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                }
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
    }

    private func photoStorageProgress(
        title: LocalizedStringKey,
        detail: String,
        completed: Int,
        total: Int
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: "photo.stack.fill")
                .font(.subheadline.weight(.semibold))
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
            ProgressView(value: Double(completed), total: Double(max(total, 1)))
        }
        .accessibilityElement(children: .combine)
    }

    private var backupFilename: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return AppLocalization.string(
            "PlantStory Backup %@",
            formatter.string(from: .now)
        )
    }

    private func prepareBackup() {
        exportDocument = PlantStoryBackupDocument(
            archive: PlantStoryBackupArchive(
                plants: plantStore.plants,
                wildFinds: wildFindStore.finds
            )
        )
        isExportingBackup = true
    }

    private func restore(_ backup: PlantStoryBackupArchive) {
        let previousPlants = plantStore.plants

        do {
            try plantStore.replaceAll(with: backup.plants)
            do {
                try wildFindStore.replaceAll(with: backup.wildFinds)
            } catch {
                try? plantStore.replaceAll(with: previousPlants)
                throw error
            }

            pendingBackup = nil
            backupNotice = BackupNotice(
                title: AppLocalization.string("Backup restored"),
                message: AppLocalization.string(
                    "Restored %@.",
                    itemSummary(for: backup)
                )
            )
        } catch {
            presentBackupError(error)
        }
    }

    private func itemSummary(for backup: PlantStoryBackupArchive) -> String {
        let plantLabel = backup.plants.count == 1
            ? AppLocalization.string("1 plant")
            : AppLocalization.string("%lld plants", Int64(backup.plants.count))
        let findLabel = backup.wildFinds.count == 1
            ? AppLocalization.string("1 wild find")
            : AppLocalization.string("%lld wild finds", Int64(backup.wildFinds.count))
        return AppLocalization.string("%@ and %@", plantLabel, findLabel)
    }

    private func presentBackupError(_ error: Error) {
        let error = error as NSError
        guard error.code != NSUserCancelledError else { return }
        backupNotice = BackupNotice(
            title: AppLocalization.string("Backup couldn’t be completed"),
            message: error.localizedDescription
        )
    }

    private func storageRow(
        icon: String,
        title: LocalizedStringKey,
        detail: LocalizedStringKey,
        usesMonospacedDetail: Bool = false
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.teal)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(detail)
                    .font(usesMonospacedDetail ? .caption.monospaced() : .footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func migrationStep(
        number: Int,
        title: LocalizedStringKey,
        detail: LocalizedStringKey
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Color.teal, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))

                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

private struct GitHubBackupActivityIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    var body: some View {
        Circle()
            .trim(from: 0.15, to: 0.85)
            .stroke(
                Color.secondary,
                style: StrokeStyle(lineWidth: 2, lineCap: .round)
            )
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                reduceMotion
                    ? nil
                    : .linear(duration: 0.8).repeatForever(autoreverses: false),
                value: isAnimating
            )
            .frame(width: 18, height: 18)
            .accessibilityHidden(true)
            .onAppear {
                isAnimating = !reduceMotion
            }
            .onChange(of: reduceMotion) { _, newValue in
                isAnimating = !newValue
            }
    }
}

private enum GitHubBackupOperation {
    case checking
    case verifying
    case uploading
    case downloading

    var title: LocalizedStringKey {
        switch self {
        case .checking:
            "Checking backup…"
        case .verifying:
            "Verifying repository…"
        case .uploading:
            "Uploading backup…"
        case .downloading:
            "Checking backup…"
        }
    }
}

private enum GitHubBackupAlert: Identifiable {
    case upload(GitHubBackupUploadPlan)
    case nothingToBackUp
    case nothingToRestore
    case uploaded(String)
    case error(String)
    case restore(GitHubBackupRestorePlan)
    case notice(title: String, message: String)

    var id: String {
        switch self {
        case .upload: "upload"
        case .nothingToBackUp: "nothingToBackUp"
        case .nothingToRestore: "nothingToRestore"
        case .uploaded: "uploaded"
        case .error: "error"
        case .restore: "restore"
        case .notice: "notice"
        }
    }
}

private struct GitHubBackupView: View {
    @EnvironmentObject private var plantStore: PlantStore
    @EnvironmentObject private var wildFindStore: WildFindStore

    @AppStorage("githubBackup.owner") private var owner = ""
    @AppStorage("githubBackup.repository") private var repositoryName = ""
    @AppStorage("githubBackup.verifiedRepository") private var verifiedRepository = ""
    @AppStorage("githubBackup.lastBackupAt") private var lastBackupTimestamp = 0.0

    @StateObject private var tokenStore = GitHubBackupTokenStore()
    @State private var tokenInput = ""
    @State private var operation: GitHubBackupOperation?
    @State private var githubBackupAlert: GitHubBackupAlert?
    @State private var estimatedBackupSize: Int?
    @State private var isEstimatingBackupSize = true
    @State private var restoreProgress: GitHubBackupRestoreProgress?
    @State private var restoreTask: Task<Void, Never>?

    private let service = GitHubBackupService()
    private let newRepositoryURL = URL(string: "https://github.com/new?visibility=private")!
    private let newTokenURL = URL(string: "https://github.com/settings/personal-access-tokens/new")!
    private let tokenHelpURL = URL(string: "https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens")!
    private let privacyURL = URL(string: "https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement")!

    var body: some View {
        Form {
            Section {
                Label {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Advanced manual backup")
                            .font(.headline)
                        Text("This option is for people comfortable managing a private GitHub repository and a fine-grained access token.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .foregroundStyle(.teal)
                }
            }

            Section {
                instructionStep(
                    number: 1,
                    title: "Create a private repository",
                    detail: "Use plantstory-backup as the Repository name, keep visibility set to Private, and select Add a README file before creating it."
                )
                Link("Create a private repository on GitHub", destination: newRepositoryURL)

                instructionStep(
                    number: 2,
                    title: "Create a fine-grained token",
                    detail: "Use PlantStory Backup as the Token name. Set Resource owner to your GitHub account, choose an expiration you can renew (such as 90 days), then under Repository access choose Only select repositories and select plantstory-backup."
                )
                instructionStep(
                    number: 3,
                    title: "Grant one repository permission",
                    detail: "Under Repository permissions, set Contents to Read and write. Leave every other permission set to No access."
                )
                Link("Create a fine-grained token on GitHub", destination: newTokenURL)
                Link("View GitHub’s token instructions", destination: tokenHelpURL)

                instructionStep(
                    number: 4,
                    title: "Verify and save",
                    detail: "Enter your GitHub username as Repository owner, enter plantstory-backup as Repository name, and paste the token you just created. PlantStory verifies the private repository before saving the token in this iPhone’s Keychain."
                )
            } header: {
                Text("Set up GitHub")
            } footer: {
                Text("Never put the token inside the repository or a backup file. Give it an expiration date and revoke it on GitHub if this iPhone is lost.")
            }

            Section {
                TextField("Repository owner", text: $owner)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.username)

                TextField("Repository name", text: $repositoryName)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField(
                    tokenStore.hasToken ? "Replace saved token (optional)" : "Fine-grained token",
                    text: $tokenInput
                )
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textContentType(.password)

                if let tokenPreview = tokenStore.tokenPreview {
                    LabeledContent("Saved token") {
                        Text(tokenPreview)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    Task { await verifyAndSave() }
                } label: {
                    actionLabel(
                        "Verify & Save",
                        systemImage: "checkmark.shield.fill",
                        isEnabled: canVerifyAndSave
                    )
                }
                .disabled(!canVerifyAndSave)

                if tokenStore.hasToken {
                    Button("Disconnect GitHub", role: .destructive) {
                        disconnect()
                    }
                    .disabled(operation != nil)
                }
            } header: {
                Text("Connection")
            } footer: {
                Text("The token is stored with device-only Keychain protection and is never included in a PlantStory backup.")
            }

            Section {
                if let restoreProgress {
                    VStack(alignment: .leading, spacing: 8) {
                        ProgressView(
                            value: Double(restoreProgress.completedBytes),
                            total: Double(max(restoreProgress.totalBytes, 1))
                        )
                        .accessibilityLabel("Restoring GitHub backup")
                        .accessibilityValue(restoreProgressText(restoreProgress))

                        Text(restoreProgressText(restoreProgress))
                            .font(.footnote)
                            .foregroundStyle(.secondary)

                        Button("Cancel Restore", role: .cancel) {
                            restoreTask?.cancel()
                        }
                    }
                } else if let operation {
                    HStack(spacing: 10) {
                        GitHubBackupActivityIndicator()
                        Text(operation.title)
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    Task { await prepareUpload() }
                } label: {
                    actionLabel(
                        "Back Up Now",
                        systemImage: "arrow.up.doc.fill",
                        isEnabled: canUseBackupActions
                    )
                }
                .disabled(!canUseBackupActions)

                Button {
                    Task { await downloadBackup() }
                } label: {
                    actionLabel(
                        "Restore from GitHub",
                        systemImage: "arrow.down.doc.fill",
                        isEnabled: canUseBackupActions
                    )
                }
                .disabled(!canUseBackupActions)

                LabeledContent("Remote folder") {
                    Text(verbatim: "plantstory/")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                LabeledContent("Estimated backup size") {
                    if let estimatedBackupSize {
                        Text(backupSizeText(estimatedBackupSize))
                            .foregroundStyle(.secondary)
                    } else if isEstimatingBackupSize {
                        ProgressView()
                            .controlSize(.small)
                            .accessibilityLabel("Calculating backup size")
                    } else {
                        Text("Unavailable")
                            .foregroundStyle(.secondary)
                    }
                }

                if lastBackupTimestamp > 0 {
                    LabeledContent("Last backup from this iPhone") {
                        Text(lastBackupText)
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Manual GitHub backup")
            } footer: {
                Text("Nothing uploads automatically. PlantStory stores a JSON manifest and individual photo files in the plantstory folder. PlantStory supports backups up to 1 GB in total. Unchanged photos are reused, and matching backups are skipped. GitHub keeps commit history when a backup changes, so the repository can grow over time. Use Export Backup for larger collections.")
            }

            Section("Privacy & recovery") {
                Text("The backup includes plants, Wild Finds, photos, notes, locations, timelines, and care history. GitHub stores this data under your GitHub account. A private repository limits access but is not end-to-end encrypted by PlantStory.")
                    .font(.subheadline)

                Text("Restoring checks the remote backup first. Matching backups are skipped. When a backup differs, PlantStory shows its date, collection size, and download size before asking. Photos download and validate one at a time, and you can cancel without replacing local data.")
                    .font(.subheadline)

                Link("Read GitHub’s Privacy Statement", destination: privacyURL)
            }
        }
        .navigationTitle("GitHub Backup")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await updateEstimatedBackupSize()
        }
        .onDisappear {
            restoreTask?.cancel()
        }
        .background {
            Color.clear
                .alert(
                    githubBackupAlert.map(githubBackupAlertTitle) ?? Text("GitHub Backup"),
                    isPresented: isShowingGitHubBackupAlert,
                    presenting: githubBackupAlert,
                    actions: githubBackupAlertActions,
                    message: githubBackupAlertMessage
                )
                .tint(.black)
        }
    }

    private var repository: GitHubBackupRepository {
        GitHubBackupRepository(owner: owner, name: repositoryName)
    }

    private var hasRepositoryDetails: Bool {
        !owner.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !repositoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasAvailableToken: Bool {
        tokenStore.hasToken || !tokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var canVerifyAndSave: Bool {
        operation == nil && hasRepositoryDetails && hasAvailableToken
    }

    private var canUseBackupActions: Bool {
        operation == nil && isConfigured
    }

    private var isConfigured: Bool {
        tokenStore.hasToken
            && tokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && currentRepositoryIdentity == verifiedRepository
    }

    private var currentRepositoryIdentity: String {
        let owner = owner.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = repositoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !owner.isEmpty, !name.isEmpty else { return "" }
        return "\(owner)/\(name)".lowercased()
    }

    private var lastBackupText: String {
        AppLocalization.dateString(
            Date(timeIntervalSince1970: lastBackupTimestamp),
            dateStyle: .medium,
            timeStyle: .short
        )
    }

    private func instructionStep(
        number: Int,
        title: LocalizedStringKey,
        detail: LocalizedStringKey
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Color.teal, in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func actionLabel(
        _ title: LocalizedStringKey,
        systemImage: String,
        isEnabled: Bool
    ) -> some View {
        Label {
            Text(title)
                .foregroundStyle(isEnabled ? Color.primary : Color.secondary)
        } icon: {
            Image(systemName: systemImage)
                .foregroundStyle(isEnabled ? Color.accentColor : Color.secondary)
        }
    }

    @MainActor
    private func verifyAndSave() async {
        operation = .verifying
        defer { operation = nil }

        do {
            let token = try availableToken()
            _ = try await service.verify(repository: repository, token: token)
            if !tokenInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                try tokenStore.save(tokenInput)
                tokenInput = ""
            }
            verifiedRepository = currentRepositoryIdentity
            githubBackupAlert = .notice(
                title: AppLocalization.string("GitHub connection verified"),
                message: AppLocalization.string(
                    "PlantStory can read and write backups in this private repository."
                )
            )
        } catch {
            present(error)
        }
    }

    @MainActor
    private func prepareUpload() async {
        guard operation == nil else { return }
        operation = .checking

        do {
            let plan = try await service.uploadPlan(
                plants: plantStore.plants,
                wildFinds: wildFindStore.finds,
                to: repository,
                token: try availableToken()
            )
            operation = nil
            if plan.hasChanges {
                githubBackupAlert = .upload(plan)
            } else {
                githubBackupAlert = .nothingToBackUp
            }
        } catch {
            operation = nil
            present(error)
        }
    }

    @MainActor
    private func uploadBackup() async {
        guard operation == nil else { return }
        githubBackupAlert = nil
        operation = .uploading
        defer { operation = nil }

        do {
            let result = try await service.upload(
                plants: plantStore.plants,
                wildFinds: wildFindStore.finds,
                to: repository,
                token: try availableToken()
            )
            switch result {
            case .uploaded:
                lastBackupTimestamp = Date.now.timeIntervalSince1970
                githubBackupAlert = .uploaded(repository.displayName)
            case .unchanged:
                githubBackupAlert = .nothingToBackUp
            }
        } catch {
            present(error)
        }
    }

    private func uploadSummary(for plan: GitHubBackupUploadPlan) -> String {
        var details = [
            AppLocalization.string(
                "Backup contents: %lld plants, %lld wild finds, and %lld photo files.",
                Int64(plan.plantCount),
                Int64(plan.wildFindCount),
                Int64(plan.photoCount)
            ),
            AppLocalization.string(
                "PlantStory will upload about %@, including %lld new or changed photo files. %lld unchanged photo files will be reused.",
                backupSizeText(plan.estimatedUploadSize),
                Int64(plan.photosToUpload),
                Int64(plan.photosToReuse)
            )
        ]
        if plan.photosToRemove > 0 {
            details.append(
                AppLocalization.string(
                    "%lld photo files will be removed from the current backup. Earlier versions remain in GitHub history.",
                    Int64(plan.photosToRemove)
                )
            )
        }
        return details.joined(separator: "\n\n")
    }

    private var isShowingGitHubBackupAlert: Binding<Bool> {
        Binding(
            get: { githubBackupAlert != nil },
            set: { isPresented in
                if !isPresented {
                    githubBackupAlert = nil
                }
            }
        )
    }

    private func githubBackupAlertTitle(_ alert: GitHubBackupAlert) -> Text {
        switch alert {
        case .upload:
            Text("Upload PlantStory backup to GitHub?")
        case .nothingToBackUp:
            Text("Nothing to back up")
        case .nothingToRestore:
            Text("Nothing to restore")
        case .uploaded:
            Text("GitHub backup saved")
        case .error:
            Text("GitHub backup couldn’t be completed")
        case .restore:
            Text("Replace local PlantStory data?")
        case let .notice(title, _):
            Text(title)
        }
    }

    @ViewBuilder
    private func githubBackupAlertActions(_ alert: GitHubBackupAlert) -> some View {
        switch alert {
        case .upload:
            Button("Cancel", role: .cancel) {}
            Button("Upload") {
                Task { await uploadBackup() }
            }
        case .nothingToBackUp, .nothingToRestore, .uploaded, .error, .notice:
            Button("OK") {}
        case let .restore(plan):
            Button("Cancel", role: .cancel) {}
            Button("Restore", role: .destructive) {
                startRestore(plan)
            }
        }
    }

    private func githubBackupAlertMessage(_ alert: GitHubBackupAlert) -> Text {
        switch alert {
        case let .upload(plan):
            Text(uploadSummary(for: plan))
        case .nothingToBackUp:
            Text(
                AppLocalization.string(
                    "Your GitHub backup already matches the plants and Wild Finds on this iPhone."
                )
            )
        case .nothingToRestore:
            Text(
                AppLocalization.string(
                    "Your GitHub backup already matches the plants and Wild Finds on this iPhone."
                )
            )
        case let .uploaded(repositoryName):
            Text(
                AppLocalization.string(
                    "Uploaded the backup to %@.",
                    repositoryName
                )
            )
        case let .error(message):
            Text(message)
        case let .restore(plan):
            Text(
                AppLocalization.string(
                    "GitHub backup from %@ contains %@ and is %@. Your current plants and Wild Finds will be replaced.",
                    AppLocalization.dateString(
                        plan.createdAt,
                        dateStyle: .medium,
                        timeStyle: .short
                    ),
                    itemSummary(
                        plantCount: plan.plantCount,
                        wildFindCount: plan.wildFindCount
                    ),
                    byteCountText(plan.totalSize)
                )
            )
        case let .notice(_, message):
            Text(message)
        }
    }

    @MainActor
    private func downloadBackup() async {
        guard operation == nil else { return }
        operation = .downloading
        defer { operation = nil }

        do {
            let result = try await service.restorePlan(
                plants: plantStore.plants,
                wildFinds: wildFindStore.finds,
                from: repository,
                token: try availableToken()
            )
            switch result {
            case let .available(plan):
                githubBackupAlert = .restore(plan)
            case .unchanged:
                githubBackupAlert = .nothingToRestore
            }
        } catch {
            present(error)
        }
    }

    private func availableToken() throws -> String {
        let enteredToken = tokenInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !enteredToken.isEmpty {
            return enteredToken
        }
        guard let savedToken = try tokenStore.token() else {
            throw GitHubBackupError.invalidToken
        }
        return savedToken
    }

    @MainActor
    private func startRestore(_ plan: GitHubBackupRestorePlan) {
        guard restoreTask == nil else { return }
        githubBackupAlert = nil
        operation = .downloading
        restoreProgress = GitHubBackupRestoreProgress(
            completedBytes: 0,
            totalBytes: plan.totalSize,
            completedPhotos: 0,
            totalPhotos: plan.photoCount
        )
        restoreTask = Task {
            await restore(plan)
        }
    }

    @MainActor
    private func restore(_ plan: GitHubBackupRestorePlan) async {
        var downloadedSnapshot: GitHubBackupSnapshot?
        defer {
            operation = nil
            restoreProgress = nil
            restoreTask = nil
        }

        do {
            let snapshot = try await service.restore(
                from: plan,
                token: try availableToken()
            ) { progress in
                await MainActor.run {
                    restoreProgress = progress
                }
            }
            downloadedSnapshot = snapshot
            try Task.checkCancellation()
            try apply(snapshot)
            downloadedSnapshot = nil

            let restoredMessage = AppLocalization.string(
                "Restored %@ from GitHub.",
                itemSummary(
                    plantCount: snapshot.plants.count,
                    wildFindCount: snapshot.wildFinds.count
                )
            )
            githubBackupAlert = .notice(
                title: AppLocalization.string("Backup restored"),
                message: restoredMessage
            )
            Task { await updateEstimatedBackupSize() }
        } catch is CancellationError {
            if let downloadedSnapshot {
                PhotoFileStore.delete(downloadedSnapshot.stagedPhotoFilenames)
            }
        } catch {
            if let downloadedSnapshot {
                PhotoFileStore.delete(downloadedSnapshot.stagedPhotoFilenames)
            }
            present(error)
        }
    }

    private func apply(_ snapshot: GitHubBackupSnapshot) throws {
        let previousPlants = plantStore.plants
        let previousWildFinds = wildFindStore.finds

        do {
            try plantStore.replaceAll(with: snapshot.plants)
            do {
                try wildFindStore.replaceAll(with: snapshot.wildFinds)
            } catch {
                try? plantStore.replaceAll(with: previousPlants)
                try? wildFindStore.replaceAll(with: previousWildFinds)
                throw error
            }
            let retainedFilenames = Set(
                plantStore.plants.flatMap(\.photos).compactMap(\.filename)
                    + wildFindStore.finds.flatMap(\.photos).compactMap(\.filename)
            )
            PhotoFileStore.deleteUnreferencedFiles(keeping: retainedFilenames)
        } catch {
            throw error
        }
    }

    private func itemSummary(plantCount: Int, wildFindCount: Int) -> String {
        let plantLabel = plantCount == 1
            ? AppLocalization.string("1 plant")
            : AppLocalization.string("%lld plants", Int64(plantCount))
        let findLabel = wildFindCount == 1
            ? AppLocalization.string("1 wild find")
            : AppLocalization.string("%lld wild finds", Int64(wildFindCount))
        return AppLocalization.string("%@ and %@", plantLabel, findLabel)
    }

    private func updateEstimatedBackupSize() async {
        isEstimatingBackupSize = true
        defer { isEstimatingBackupSize = false }
        estimatedBackupSize = try? await service.estimatedBackupSize(
            plants: plantStore.plants,
            wildFinds: wildFindStore.finds
        )
    }

    private func backupSizeText(_ byteCount: Int) -> String {
        let estimated = byteCountText(byteCount)
        let limit = byteCountText(GitHubBackupService.maximumBackupSize)
        return AppLocalization.string("%@ of %@", estimated, limit)
    }

    private func byteCountText(_ byteCount: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .memory
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        return formatter.string(fromByteCount: Int64(byteCount))
    }

    private func restoreProgressText(_ progress: GitHubBackupRestoreProgress) -> String {
        AppLocalization.string(
            "%@ of %@ · %lld of %lld photos",
            byteCountText(progress.completedBytes),
            byteCountText(progress.totalBytes),
            Int64(progress.completedPhotos),
            Int64(progress.totalPhotos)
        )
    }

    private func disconnect() {
        do {
            try tokenStore.delete()
            tokenInput = ""
            owner = ""
            repositoryName = ""
            verifiedRepository = ""
            lastBackupTimestamp = 0
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        githubBackupAlert = .error(error.localizedDescription)
    }
}

private struct CreditsView: View {
    @StateObject private var tipJar = TipJarStore()

    private let tippingEnabled = false
    private let forest = Color(red: 0.035, green: 0.20, blue: 0.105)
    private let panel = Color(red: 0.105, green: 0.31, blue: 0.19)
    private let lime = Color(red: 0.36, green: 0.82, blue: 0.12)
    private let seedlingGreen = Color(red: 0.76, green: 0.92, blue: 0.64)
    private let sproutGreen = Color(red: 0.43, green: 0.85, blue: 0.20)
    private let gardenGreen = Color(red: 0.12, green: 0.67, blue: 0.30)
    private let cardIconSize: CGFloat = 42
    // Replace this placeholder with the final public repository URL when it is ready.
    private let sourceCodeURL = URL(string: "https://github.com/zicodeng/PlantStory")!

    private var cardIconFont: Font {
        .headline.weight(.semibold)
    }

    private var cardIconForeground: Color {
        forest
    }

    private var cardTitleFont: Font {
        .system(.headline, design: .serif, weight: .semibold)
    }

    private var cardSubtitleFont: Font {
        .subheadline
    }

    var body: some View {
        ZStack {
            forest.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 16) {
                        GrowingStoryEmblem()

                        VStack(spacing: 7) {
                            Text("PlantStory")
                                .font(.system(size: 34, weight: .semibold, design: .serif))
                                .foregroundStyle(.white)

                            Text("Vibe-coded with love by Zico")
                                .font(.system(.headline, design: .serif, weight: .medium))
                                .foregroundStyle(.white.opacity(0.82))
                        }
                    }
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 18) {
                        creditRow(
                            icon: "sparkles",
                            title: "Fully vibe-coded",
                            description: "PlantStory was brought to life through ideas, conversation, and joyful experimentation with AI."
                        )

                        Divider()
                            .overlay(.white.opacity(0.1))

                        Link(destination: sourceCodeURL) {
                            creditRow(
                                icon: "chevron.left.forwardslash.chevron.right",
                                title: "Open source",
                                description: "The complete source code is open for you to download, explore, and build upon.",
                                linkText: "github.com/zicodeng/PlantStory",
                                trailingIcon: "arrow.up.right"
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Opens the PlantStory source code on GitHub")

                        Divider()
                            .overlay(.white.opacity(0.1))

                        creditRow(
                            icon: "slider.horizontal.3",
                            title: "Fully customizable",
                            description: "Make it yours. Change the colors, add new ideas, and start vibe coding your own version."
                        )
                    }
                    .padding(20)
                    .background(panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(.white.opacity(0.08), lineWidth: 1)
                    }

                    githubStarCard

                    if tippingEnabled {
                        supportCard
                    }

                    Text("Thank you for helping this little garden grow.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                        .padding(.top, 2)
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Credits & Contributors")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(forest, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .tint(lime)
        .task {
            guard tippingEnabled else { return }
            await tipJar.loadProducts()
        }
        .alert(item: $tipJar.notice) { notice in
            Alert(
                title: Text(notice.title),
                message: Text(notice.message),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    private var githubStarCard: some View {
        Link(destination: sourceCodeURL) {
            HStack(spacing: 14) {
                Image(systemName: "star.fill")
                    .font(cardIconFont)
                    .foregroundStyle(cardIconForeground)
                    .frame(width: cardIconSize, height: cardIconSize)
                    .background(lime, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text("Star PlantStory on GitHub")
                        .font(cardTitleFont)
                        .foregroundStyle(.white)

                    Text("Enjoying the app? A star helps more plant lovers discover the project.")
                        .font(cardSubtitleFont)
                        .foregroundStyle(.white.opacity(0.66))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "arrow.up.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.42))
            }
            .padding(20)
            .contentShape(Rectangle())
            .background(panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(.white.opacity(0.08), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the PlantStory repository where you can star the project")
    }

    private var supportCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 14) {
                Image(systemName: "sun.max.fill")
                    .font(cardIconFont)
                    .foregroundStyle(cardIconForeground)
                    .frame(width: cardIconSize, height: cardIconSize)
                    .background(lime, in: Circle())

                VStack(alignment: .leading, spacing: 5) {
                    Text("Help this garden grow")
                        .font(cardTitleFont)
                        .foregroundStyle(.white)

                    Text("Choose a little boost for future PlantStory ideas.")
                        .font(cardSubtitleFont)
                        .foregroundStyle(.white.opacity(0.66))
                }
            }

            if !tippingEnabled {
                staticSupportOptions
            } else if tipJar.isLoading {
                HStack(spacing: 10) {
                    ProgressView()
                        .tint(lime)
                    Text("Loading support options…")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.68))
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 16)
            } else if tipJar.products.isEmpty {
                VStack(spacing: 10) {
                    Text(
                        tipJar.loadingError
                            ?? AppLocalization.string("Support options are not available yet.")
                    )
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.66))
                        .multilineTextAlignment(.center)

                    Button("Try again") {
                        Task { await tipJar.loadProducts(force: true) }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(lime)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            } else {
                VStack(spacing: 10) {
                    ForEach(tipJar.products, id: \.id) { product in
                        let tierColor = supportTierColor(for: product)

                        Button {
                            Task { await tipJar.purchase(product) }
                        } label: {
                            HStack(spacing: 12) {
                                Text(product.displayName)
                                    .font(.subheadline.weight(.semibold))

                                Spacer()

                                if tipJar.purchasingProductID == product.id {
                                    ProgressView()
                                        .tint(forest)
                                } else {
                                    Text(product.displayPrice)
                                        .font(.subheadline.weight(.bold))
                                }
                            }
                            .foregroundStyle(forest)
                            .padding(.horizontal, 16)
                            .frame(height: 48)
                            .background(tierColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(tipJar.purchasingProductID != nil)
                        .accessibilityHint("Makes an optional in-app purchase to support the developer")
                    }
                }
            }

            Text("Completely optional. Tips do not unlock features or change how PlantStory works.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(20)
        .background(panel, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.08), lineWidth: 1)
        }
        .allowsHitTesting(tippingEnabled)
        .accessibilityHidden(!tippingEnabled)
        .saturation(tippingEnabled ? 1 : 0.55)
        .blur(radius: tippingEnabled ? 0 : 0.8)
        .overlay {
            if !tippingEnabled {
                tippingDisabledOverlay
            }
        }
    }

    private var staticSupportOptions: some View {
        VStack(spacing: 10) {
            staticSupportOption(
                name: "Plant a seed",
                price: "$1.99",
                color: seedlingGreen
            )
            staticSupportOption(
                name: "Nurture a sprout",
                price: "$4.99",
                color: sproutGreen
            )
            staticSupportOption(
                name: "Grow the garden",
                price: "$9.99",
                color: gardenGreen
            )
        }
    }

    private func staticSupportOption(
        name: LocalizedStringKey,
        price: String,
        color: Color
    ) -> some View {
        HStack(spacing: 12) {
            Text(name)
                .font(.subheadline.weight(.semibold))

            Spacer()

            Text(price)
                .font(.subheadline.weight(.bold))
        }
        .foregroundStyle(forest)
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var tippingDisabledOverlay: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(lime)

                Image(systemName: "heart.fill")
                    .font(cardIconFont)
                    .foregroundStyle(cardIconForeground)
            }
            .frame(width: cardIconSize, height: cardIconSize)

            Text("The tip jar is taking root")
                .font(cardTitleFont)
                .foregroundStyle(.white)

            Text("No tip needed right now. A GitHub star and a little extra love for your plants are more than enough.")
                .font(cardSubtitleFont)
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(22)
        .background(
            LinearGradient(
                colors: [panel.opacity(0.74), forest.opacity(0.68)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("No tip needed right now. A GitHub star and caring for your plants are more than enough.")
    }

    private func supportTierColor(for product: Product) -> Color {
        switch product.id {
        case "com.zicodeng.PlantStory.tip.small":
            return seedlingGreen
        case "com.zicodeng.PlantStory.tip.regular":
            return sproutGreen
        default:
            return gardenGreen
        }
    }

    private func creditRow(
        icon: String,
        title: LocalizedStringKey,
        description: LocalizedStringKey,
        linkText: String? = nil,
        trailingIcon: String? = nil
    ) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(cardIconFont)
                .foregroundStyle(cardIconForeground)
                .frame(width: cardIconSize, height: cardIconSize)
                .background(lime, in: Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(cardTitleFont)
                    .foregroundStyle(.white)

                Text(description)
                    .font(cardSubtitleFont)
                    .foregroundStyle(.white.opacity(0.66))
                    .fixedSize(horizontal: false, vertical: true)

                if let linkText {
                    Text(linkText)
                        .font(.caption.monospaced())
                        .foregroundStyle(lime)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let trailingIcon {
                Image(systemName: trailingIcon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.42))
                    .padding(.top, 3)
            }
        }
        .contentShape(Rectangle())
    }
}

private struct GrowingStoryEmblem: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var balloonsFloating = false

    private let forest = Color(red: 0.035, green: 0.20, blue: 0.105)
    private let panel = Color(red: 0.105, green: 0.31, blue: 0.19)
    private let botanical = Color(red: 0.08, green: 0.45, blue: 0.24)
    private let lime = Color(red: 0.36, green: 0.82, blue: 0.12)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [panel.opacity(0.92), forest.opacity(0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(.white.opacity(0.08))
                .frame(width: 150, height: 150)

            Image(systemName: "leaf.fill")
                .font(.system(size: 92, weight: .bold))
                .foregroundStyle(botanical.opacity(0.28))
                .rotationEffect(.degrees(-30))
                .offset(x: -58, y: 24)

            Image(systemName: "leaf.fill")
                .font(.system(size: 78, weight: .bold))
                .foregroundStyle(lime.opacity(0.17))
                .rotationEffect(.degrees(34))
                .offset(x: 61, y: 30)

            LoveBalloon(
                color: Color(red: 0.94, green: 0.19, blue: 0.31),
                size: 50,
                stringHeight: 52,
                sway: -2.5,
                duration: 3.2,
                delay: 0.35,
                isFloating: balloonsFloating
            )
            .offset(x: -62, y: 18)

            LoveBalloon(
                color: Color(red: 0.98, green: 0.27, blue: 0.38),
                size: 72,
                stringHeight: 64,
                sway: 2,
                duration: 3.6,
                delay: 0,
                isFloating: balloonsFloating
            )
            .offset(y: 12)

            LoveBalloon(
                color: Color(red: 0.88, green: 0.12, blue: 0.25),
                size: 43,
                stringHeight: 47,
                sway: 3,
                duration: 2.9,
                delay: 0.7,
                isFloating: balloonsFloating
            )
            .offset(x: 64, y: 25)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 210)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three heart balloons floating over botanical leaves")
        .onAppear {
            balloonsFloating = !reduceMotion
        }
        .onChange(of: reduceMotion) { _, shouldReduceMotion in
            balloonsFloating = !shouldReduceMotion
        }
    }
}

private struct LoveBalloon: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let color: Color
    let size: CGFloat
    let stringHeight: CGFloat
    let sway: Double
    let duration: Double
    let delay: Double
    let isFloating: Bool

    var body: some View {
        VStack(spacing: -3) {
            Image(systemName: "heart.fill")
                .font(.system(size: size, weight: .bold))
                .foregroundStyle(color)
                .overlay(alignment: .topLeading) {
                    Circle()
                        .fill(.white.opacity(0.26))
                        .frame(width: size * 0.13, height: size * 0.13)
                        .offset(x: size * 0.25, y: size * 0.25)
                }
                .shadow(color: color.opacity(0.2), radius: 7, y: 5)

            BalloonString(sway: sway)
                .stroke(.white.opacity(0.42), style: StrokeStyle(lineWidth: 1.25, lineCap: .round))
                .frame(width: 25, height: stringHeight)
        }
        .offset(y: isFloating ? -8 : 5)
        .rotationEffect(.degrees(isFloating ? sway : -sway))
        .animation(
            reduceMotion
                ? nil
                : .easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
                    .delay(delay),
            value: isFloating
        )
    }
}

private struct BalloonString: Shape {
    let sway: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let direction: CGFloat = sway < 0 ? -1 : 1

        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.midX + (7 * direction), y: rect.height * 0.34),
            control2: CGPoint(x: rect.midX - (6 * direction), y: rect.height * 0.68)
        )
        return path
    }
}
