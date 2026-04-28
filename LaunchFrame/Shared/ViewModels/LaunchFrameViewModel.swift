import SwiftUI
import Combine
import UniformTypeIdentifiers
import AppKit
import AVKit
import AVFoundation

@MainActor
final class LaunchFrameViewModel: ObservableObject {
    private static let recentProjectsDefaultsKey = "LaunchFrameRecentProjects"
    private static let appearancePreferenceDefaultsKey = "LaunchFrameAppearancePreference"

    enum AppearancePreference: String, CaseIterable, Identifiable {
        case auto
        case dark
        case light

        var id: String { rawValue }

        var displayName: String {
            switch self {
            case .auto: return "Auto"
            case .dark: return "Dark"
            case .light: return "Light"
            }
        }

        var preferredColorScheme: ColorScheme? {
            switch self {
            case .auto: return nil
            case .dark: return .dark
            case .light: return .light
            }
        }
    }

    @Published var sets: [ScreenshotSet] = [ScreenshotSet.makeDefault(index: 1)]
    @Published var selectedSetID: UUID?
    @Published var appProfiles: [AppProfile] = AppProfile.defaults
    @Published var selectedAppProfileID: UUID? = AppProfile.defaults.first?.id
    @Published var currentProjectURL: URL?
    @Published var recentProjectURLs: [URL] = []
    @Published var autosaveEnabled: Bool = true
    @Published var hasUnsavedChanges: Bool = false
    @Published var lastSavedDate: Date?
    @Published var lastModifiedDate: Date?
    @Published var showAboutPanel: Bool = false
    @Published var showHelpPanel: Bool = false

    @Published var statusMessage = ""
    @Published var selectedTemplateID: String = TemplateStyle.defaultStyle.id
    @Published var selectedColorPresetID: String = ColorPreset.defaultPreset.id
    @Published var selectedTextPresetCategory: TextPresetCategory = .hero
    @Published var selectedTextPresetID: String = TextPreset.all.first?.id ?? ""
    @Published var selectedExportProfileID: String = ExportProfile.defaultProfile.id
    @Published var validationIssuesForSelectedSet: [ScreenshotValidationIssue] = []
    @Published var validationIssuesForProject: [ScreenshotValidationIssue] = []
    @Published var activeVideoPlayer: AVPlayer?
    @Published var isActiveVideoPlaying: Bool = false
    @Published private(set) var selectedVideoDurationSeconds: Double = 0
    @Published var latestExportReport: ExportReport?
    @Published var appearancePreference: AppearancePreference = .auto {
        didSet {
            UserDefaults.standard.set(appearancePreference.rawValue, forKey: Self.appearancePreferenceDefaultsKey)
        }
    }

    let imageImportService: ImageImportService
    let exportService: ExportService
    let projectStorageService: ProjectStorageService
    let exportNamingService: ExportNamingService
    let validationService: ValidationService

    private var imageCache: [UUID: NSImage] = [:]
    private var playerCache: [UUID: AVPlayer] = [:]
    private var cancellables: Set<AnyCancellable> = []
    private var suppressAutosave = false
    private var suppressDirtyTracking = false

    init(
        imageImportService: ImageImportService,
        exportService: ExportService,
        projectStorageService: ProjectStorageService,
        exportNamingService: ExportNamingService? = nil,
        validationService: ValidationService? = nil
    ) {
        self.imageImportService = imageImportService
        self.exportService = exportService
        self.projectStorageService = projectStorageService
        self.exportNamingService = exportNamingService ?? ExportNamingService()
        self.validationService = validationService ?? ValidationService(exportNamingService: self.exportNamingService)
        self.appearancePreference = Self.loadAppearancePreference()
        self.recentProjectURLs = Self.loadRecentProjectURLs()
        self.selectedSetID = sets.first?.id
        ensureSelectedPageExists()
        syncTemplateSelectionFromPage()
        runValidation()
        setupAutosavePipeline()
    }

    // MARK: - Computed State

    var dropTypes: [String] {
        [UTType.fileURL.identifier]
    }

    var selectedSet: ScreenshotSet? {
        guard let selectedSetID else { return nil }
        return sets.first(where: { $0.id == selectedSetID })
    }

    var selectedAppProfile: AppProfile? {
        guard let selectedAppProfileID else { return nil }
        return appProfiles.first(where: { $0.id == selectedAppProfileID })
    }

    var pagesInSelectedSet: [ScreenshotPage] {
        selectedSet?.pages ?? []
    }

    var selectedPageID: UUID? {
        selectedSet?.selectedPageID
    }

    var selectedPage: ScreenshotPage? {
        guard let selectedPageID else { return nil }
        return selectedSet?.pages.first(where: { $0.id == selectedPageID })
    }

    var selectedSetName: String {
        selectedSet?.name ?? "No Set"
    }

    var selectedAppProfileName: String {
        selectedAppProfile?.displayName ?? "No Profile"
    }

    var selectedPageName: String {
        selectedPage?.name ?? "No Page"
    }

    var availableLocalizationLanguages: [LocalizationLanguage] {
        LocalizationLanguage.allCases
    }

    var availableLanguages: [LocalizationLanguage] {
        availableLocalizationLanguages
    }

    var activeLanguageDisplayName: String {
        selectedPage?.activeLanguage.displayName ?? LocalizationLanguage.english.displayName
    }

    var missingLocalizationLanguages: [LocalizationLanguage] {
        guard let page = selectedPage else { return [] }
        let existing = Set(page.localizedCopies.map(\.language))
        return LocalizationLanguage.allCases.filter { !existing.contains($0) }
    }

    var missingLanguagesForSelectedPage: [LocalizationLanguage] {
        missingLocalizationLanguages
    }

    var activeLocalizedTitleText: String {
        guard let page = selectedPage else { return "" }
        return localizedCopy(for: page, language: page.activeLanguage)?.titleText ?? page.titleText
    }

    var activeLocalizedSubtitleText: String {
        guard let page = selectedPage else { return "" }
        return localizedCopy(for: page, language: page.activeLanguage)?.subtitleText ?? page.subtitleText
    }

    var availableTextPresetCategories: [TextPresetCategory] {
        TextPresetCategory.allCases
    }

    var availableTextPresets: [TextPreset] {
        TextPreset.all
    }

    var filteredTextPresets: [TextPreset] {
        availableTextPresets.filter { $0.category == selectedTextPresetCategory }
    }

    var selectedTextPreset: TextPreset {
        if let current = availableTextPresets.first(where: { $0.id == selectedTextPresetID }) {
            return current
        }
        return filteredTextPresets.first ?? availableTextPresets.first ?? TextPreset(
            id: "fallback",
            displayName: "Fallback",
            category: .hero,
            titleText: "",
            subtitleText: "",
            recommendedFor: "",
            tone: nil
        )
    }

    var availableTemplates: [TemplateStyle] {
        TemplateStyle.all
    }

    var availableAppProfiles: [AppProfile] {
        appProfiles
    }

    var selectedTemplate: TemplateStyle {
        TemplateStyle.all.first(where: { $0.id == selectedTemplateID }) ?? .defaultStyle
    }

    var availableExportProfiles: [ExportProfile] {
        ExportProfile.all
    }

    var availableColorPresets: [ColorPreset] {
        ColorPreset.all
    }

    var selectedColorPreset: ColorPreset {
        ColorPreset.all.first(where: { $0.id == selectedColorPresetID }) ?? .defaultPreset
    }

    var selectedExportProfile: ExportProfile {
        ExportProfile.all.first(where: { $0.id == selectedExportProfileID }) ?? .defaultProfile
    }

    var availableFrameStyles: [DeviceFrameStyle] {
        DeviceFrameStyle.all
    }

    var manualFrameStyle: DeviceFrameStyle {
        DeviceFrameStyle.style(for: selectedPage?.manualFrameStyleID ?? selectedPage?.frameStyleID)
    }

    var effectiveFrameStyle: DeviceFrameStyle {
        guard let page = selectedPage else { return .none }
        if page.autoMatchFrameEnabled {
            if let official = DeviceFrameStyle.autoMatchedOfficialStyle(for: page.devicePreset),
               official.hasAvailableOfficialAsset() {
                return official
            }
            if page.frameEnabled {
                let fallback = DeviceFrameStyle.bestGenericStyle(for: page.devicePreset)
                return fallback
            }
            return .none
        }
        return manualFrameStyle
    }

    var availableFontWeights: [TemplateFontWeight] {
        TemplateFontWeight.allCases
    }

    var availableFontNames: [String] {
        let common = ["System", "Helvetica Neue", "Avenir Next", "Futura", "Georgia", "Menlo"]
        let available = NSFontManager.shared.availableFontFamilies.sorted()
        var merged = common
        for font in available where !merged.contains(font) {
            merged.append(font)
        }
        return merged
    }

    func template(for page: ScreenshotPage?) -> TemplateStyle {
        guard let templateID = page?.selectedTemplateName else { return .defaultStyle }
        return TemplateStyle.all.first(where: { $0.id == templateID }) ?? .defaultStyle
    }

    var selectedPreset: DevicePreset {
        selectedPage?.devicePreset ?? .iphone69Portrait
    }

    var importedImage: NSImage? {
        guard let page = selectedPage else { return nil }
        return imageCache[page.id] ?? page.screenshotPNGData.flatMap { imageImportService.imageFromPNGData($0) }
    }

    var selectedVideoURL: URL? {
        guard let path = selectedPage?.videoFilePath, !path.isEmpty else { return nil }
        return URL(fileURLWithPath: path)
    }

    var hasSelectedVideoFile: Bool {
        guard let url = selectedVideoURL else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    var effectiveVideoDuration: Double {
        let total = selectedVideoDurationSeconds
        guard total.isFinite, total > 0 else { return 0 }
        let start = max(selectedPage?.videoTrimStartSeconds ?? 0, 0)
        let end = min(selectedPage?.videoTrimEndSeconds ?? total, total)
        return max(end - start, 0)
    }

    var totalVideoDuration: Double {
        selectedVideoDurationSeconds
    }

    var effectiveVideoDurationLabel: String {
        formatDuration(seconds: effectiveVideoDuration)
    }

    var hasSelectedSet: Bool { selectedSet != nil }
    var hasSelectedPage: Bool { selectedPage != nil }
    var canDeleteSet: Bool { sets.count > 1 && hasSelectedSet }
    var canDuplicateSet: Bool { hasSelectedSet }
    var canRenameSet: Bool { hasSelectedSet }
    var canDeletePage: Bool { pagesInSelectedSet.count > 1 && hasSelectedPage }
    var canDuplicatePage: Bool { hasSelectedPage }
    var canRenamePage: Bool { hasSelectedPage }
    var canMovePageUp: Bool { (selectedPageIndex ?? 0) > 0 }
    var canMovePageDown: Bool {
        guard let selectedPageIndex else { return false }
        return selectedPageIndex < pagesInSelectedSet.count - 1
    }
    var canExportSelectedPage: Bool { hasSelectedPage }
    var canExportSelectedVideo: Bool {
        guard let page = selectedPage, page.contentMode == .video else { return false }
        return hasSelectedVideoFile
    }
    var latestExportReportSummary: String {
        guard let report = latestExportReport else { return "No export report yet" }
        let setName = selectedSet?.name ?? "N/A"
        let warnings = report.warnings.isEmpty ? "none" : report.warnings.joined(separator: "; ")
        return """
        Export completed:
        - App: \(selectedSet?.appName ?? "N/A")
        - Set: \(setName)
        - Files: \(report.exportedFiles.count)
        - Location: \(report.outputFolderPath)
        - Warnings: \(warnings)
        """
    }
    var canExportAllPagesInSet: Bool { !(selectedSet?.pages.isEmpty ?? true) }
    var canExportAllSets: Bool { !sets.isEmpty }
    var usesGenericFrameStyle: Bool { effectiveFrameStyle.isGeneric }
    var hasBlockingValidationErrors: Bool {
        validationIssuesForProject.contains(where: { $0.severity == .error })
    }
    var windowTitle: String {
        let base = currentProjectURL?.lastPathComponent ?? "LaunchFrame"
        return hasUnsavedChanges ? "\(base) *" : base
    }

    // MARK: - Set Operations

    func addSet() {
        let newSet = ScreenshotSet.makeDefault(index: sets.count + 1)
        sets.append(newSet)
        selectedSetID = newSet.id
        syncTemplateSelectionFromPage()
        statusMessage = "Dodat je novi screenshot set."
    }

    func duplicateSelectedSet() {
        guard let sourceSet = selectedSet,
              let sourceIndex = selectedSetIndex else { return }

        var duplicatedSet = sourceSet
        duplicatedSet.id = UUID()
        duplicatedSet.name = sourceSet.name + " Copy"

        var pageIDMap: [UUID: UUID] = [:]
        duplicatedSet.pages = sourceSet.pages.map { page in
            var updatedPage = page
            let newPageID = UUID()
            pageIDMap[page.id] = newPageID
            updatedPage.id = newPageID
            return updatedPage
        }

        if let oldSelectedPageID = sourceSet.selectedPageID {
            duplicatedSet.selectedPageID = pageIDMap[oldSelectedPageID]
        } else {
            duplicatedSet.selectedPageID = duplicatedSet.pages.first?.id
        }

        for (oldID, newID) in pageIDMap {
            if let image = imageCache[oldID] {
                imageCache[newID] = image
            }
        }

        sets.insert(duplicatedSet, at: sourceIndex + 1)
        selectedSetID = duplicatedSet.id
        syncTemplateSelectionFromPage()
        statusMessage = "Screenshot set je dupliran."
    }

    func deleteSelectedSet() {
        guard sets.count > 1, let index = selectedSetIndex else { return }
        let removedSet = sets[index]
        sets.remove(at: index)

        for page in removedSet.pages {
            imageCache.removeValue(forKey: page.id)
        }

        selectedSetID = sets[min(index, sets.count - 1)].id
        ensureSelectedPageExists()
        syncTemplateSelectionFromPage()
        statusMessage = "Screenshot set je obrisan."
    }

    func renameSelectedSet() {
        guard let set = selectedSet else { return }
        renameSelectedSet(to: set.name)
    }

    func renameSelectedSet(to newName: String) {
        updateSelectedSet { set in
            set.name = sanitizeSetName(newName)
        }
    }

    func selectSet(id: UUID) {
        guard sets.contains(where: { $0.id == id }) else { return }
        selectedSetID = id
        ensureSelectedPageExists()
        syncTemplateSelectionFromPage()
        runValidation()
    }

    // MARK: - App Profile Operations

    func addAppProfile() {
        let profile = AppProfile.makeDefault(index: appProfiles.count + 1)
        appProfiles.append(profile)
        selectedAppProfileID = profile.id
        statusMessage = "Dodat je novi app profile."
    }

    func duplicateSelectedAppProfile() {
        guard let selected = selectedAppProfile,
              let sourceIndex = appProfiles.firstIndex(where: { $0.id == selected.id }) else { return }
        var copy = selected
        copy.id = UUID()
        copy.displayName = selected.displayName + " Copy"
        appProfiles.insert(copy, at: sourceIndex + 1)
        selectedAppProfileID = copy.id
        statusMessage = "App profile je dupliran."
    }

    func deleteSelectedAppProfile() {
        guard appProfiles.count > 1,
              let selectedID = selectedAppProfileID,
              let index = appProfiles.firstIndex(where: { $0.id == selectedID }) else { return }
        appProfiles.remove(at: index)
        selectedAppProfileID = appProfiles[min(index, appProfiles.count - 1)].id
        statusMessage = "App profile je obrisan."
    }

    func selectAppProfile(id: UUID) {
        guard appProfiles.contains(where: { $0.id == id }) else { return }
        selectedAppProfileID = id
    }

    func applySelectedAppProfileToCurrentSet() {
        guard let profile = selectedAppProfile else { return }
        updateSelectedSet { set in
            set.appName = profile.appName
            if let firstPlatform = profile.defaultTargetPlatforms.first, !firstPlatform.isEmpty {
                set.targetPlatformLabel = firstPlatform
            }
        }
        if let exportProfileID = profile.defaultExportProfileID,
           availableExportProfiles.contains(where: { $0.id == exportProfileID }) {
            selectedExportProfileID = exportProfileID
        }
        if let textCategory = profile.defaultTextPresetCategory {
            selectedTextPresetCategory = textCategory
            selectedTextPresetID = filteredTextPresets.first?.id ?? selectedTextPresetID
        }
        statusMessage = "App profile primenjen na trenutni set."
        runValidation()
    }

    func applySelectedAppProfileToSelectedPage() {
        guard let profile = selectedAppProfile else { return }
        if let colorPresetID = profile.defaultColorPresetID,
           let colorPreset = availableColorPresets.first(where: { $0.id == colorPresetID }) {
            applyColorPreset(colorPreset)
        }
        if let templateID = profile.defaultTemplateID,
           let template = availableTemplates.first(where: { $0.id == templateID }) {
            applyTemplate(template)
        }
        statusMessage = "App profile primenjen na izabranu stranicu."
        runValidation()
    }

    // MARK: - Page Operations (inside selected set)

    func addPage() {
        let newPage = ScreenshotPage.makeDefault(index: pagesInSelectedSet.count + 1)
        updateSelectedSet { set in
            set.pages.append(newPage)
            set.selectedPageID = newPage.id
        }
        syncTemplateSelectionFromPage()
        statusMessage = "Dodata je nova stranica."
    }

    func duplicateSelectedPage() {
        guard let selectedPage,
              let pageIndex = selectedPageIndex else { return }

        var duplicated = selectedPage
        duplicated.id = UUID()
        duplicated.name = selectedPage.name + " Copy"

        updateSelectedSet { set in
            set.pages.insert(duplicated, at: pageIndex + 1)
            set.selectedPageID = duplicated.id
        }

        if let image = imageCache[selectedPage.id] {
            imageCache[duplicated.id] = image
        }

        syncTemplateSelectionFromPage()
        statusMessage = "Stranica je duplirana."
    }

    func deleteSelectedPage() {
        guard pagesInSelectedSet.count > 1,
              let pageIndex = selectedPageIndex else { return }

        let removedID = pagesInSelectedSet[pageIndex].id

        updateSelectedSet { set in
            set.pages.remove(at: pageIndex)
            set.selectedPageID = set.pages[min(pageIndex, set.pages.count - 1)].id
        }

        imageCache.removeValue(forKey: removedID)
        syncTemplateSelectionFromPage()
        statusMessage = "Stranica je obrisana."
    }

    func renameSelectedPage() {
        guard let page = selectedPage else { return }
        renameSelectedPage(to: page.name)
    }

    func renameSelectedPage(to newName: String) {
        updateSelectedPage { page in
            page.name = sanitizePageName(newName)
        }
    }

    func moveSelectedPageUp() {
        guard let index = selectedPageIndex, index > 0 else { return }
        updateSelectedSet { set in
            set.pages.swapAt(index, index - 1)
        }
        statusMessage = "Stranica pomerena nagore."
    }

    func moveSelectedPageDown() {
        guard let index = selectedPageIndex, index < pagesInSelectedSet.count - 1 else { return }
        updateSelectedSet { set in
            set.pages.swapAt(index, index + 1)
        }
        statusMessage = "Stranica pomerena nadole."
    }

    func selectNextPage() {
        guard let index = selectedPageIndex, !pagesInSelectedSet.isEmpty else { return }
        let nextIndex = min(index + 1, pagesInSelectedSet.count - 1)
        selectPage(id: pagesInSelectedSet[nextIndex].id)
    }

    func selectPreviousPage() {
        guard let index = selectedPageIndex, !pagesInSelectedSet.isEmpty else { return }
        let previousIndex = max(index - 1, 0)
        selectPage(id: pagesInSelectedSet[previousIndex].id)
    }

    func selectNextSet() {
        guard let index = selectedSetIndex, !sets.isEmpty else { return }
        let nextIndex = min(index + 1, sets.count - 1)
        selectSet(id: sets[nextIndex].id)
    }

    func selectPreviousSet() {
        guard let index = selectedSetIndex, !sets.isEmpty else { return }
        let previousIndex = max(index - 1, 0)
        selectSet(id: sets[previousIndex].id)
    }

    func selectPage(id: UUID) {
        guard pagesInSelectedSet.contains(where: { $0.id == id }) else { return }
        updateSelectedSet { set in
            set.selectedPageID = id
        }
        syncTemplateSelectionFromPage()
        runValidation()
    }

    func duplicateSelectedSetFromShortcut() {
        guard !isEditingTextField else { return }
        duplicateSelectedSet()
    }

    func duplicateSelectedPageFromShortcut() {
        guard !isEditingTextField else { return }
        duplicateSelectedPage()
    }

    func addPageFromShortcut() {
        guard !isEditingTextField else { return }
        addPage()
    }

    func selectNextPageFromShortcut() {
        guard !isEditingTextField else { return }
        selectNextPage()
    }

    func selectPreviousPageFromShortcut() {
        guard !isEditingTextField else { return }
        selectPreviousPage()
    }

    func selectNextSetFromShortcut() {
        guard !isEditingTextField else { return }
        selectNextSet()
    }

    func selectPreviousSetFromShortcut() {
        guard !isEditingTextField else { return }
        selectPreviousSet()
    }

    func deleteSelectedPageWithConfirmation() {
        guard canDeletePage else { return }
        guard !isEditingTextField else { return }
        let alert = NSAlert()
        alert.messageText = "Delete selected page?"
        alert.informativeText = "This action cannot be undone."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Delete")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            deleteSelectedPage()
        }
    }

    func deleteSelectedSetWithConfirmation() {
        guard canDeleteSet else { return }
        guard !isEditingTextField else { return }
        let alert = NSAlert()
        alert.messageText = "Delete selected set?"
        alert.informativeText = "This action cannot be undone."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Delete")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            deleteSelectedSet()
        }
    }

    func applySelectedTemplateQuickAction() {
        applyTemplate(selectedTemplate)
    }

    func applySelectedColorPresetQuickAction() {
        applyColorPreset(selectedColorPreset)
    }

    func applyRandomTextPresetQuickAction() {
        applyRandomTextPresetInSelectedCategory()
    }

    // MARK: - Import / Export

    func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let first = providers.first else { return false }

        first.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { [weak self] item, error in
            guard let self else { return }
            Task { @MainActor in
                if let error {
                    self.statusMessage = "Greška pri drag-and-drop importu: \(error.localizedDescription)"
                    return
                }

                guard let data = item as? Data,
                      let url = URL(dataRepresentation: data, relativeTo: nil) else {
                    self.statusMessage = "Neuspešno čitanje drop podataka."
                    return
                }

                do {
                    let imported = try self.imageImportService.importImage(from: url)
                    self.setImage(imported.image, pngData: imported.pngData)
                    self.statusMessage = "Slika importovana: \(url.lastPathComponent)"
                } catch {
                    self.statusMessage = error.localizedDescription
                }
            }
        }

        return true
    }

    func selectImageFromDisk() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .heic, .tiff]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            let imported = try imageImportService.importImage(from: url)
            setImage(imported.image, pngData: imported.pngData)
            statusMessage = "Učitana slika: \(url.lastPathComponent)"
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func selectVideoFromDisk() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie, .mpeg4Movie]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false

        guard panel.runModal() == .OK, let url = panel.url else { return }

        guard FileManager.default.fileExists(atPath: url.path) else {
            statusMessage = "Video fajl ne postoji na putanji."
            return
        }

        updateSelectedPage { page in
            page.videoFilePath = url.path
            page.contentMode = .video
            page.videoTrimStartSeconds = 0
            page.videoTrimEndSeconds = nil
        }
        Task {
            let safeTotal = await self.loadVideoDurationSeconds(for: url)
            await MainActor.run {
                self.updateSelectedPage { page in
                    if page.videoFilePath == url.path {
                        page.videoTrimEndSeconds = safeTotal > 0 ? safeTotal : nil
                    }
                }
                self.syncVideoPlayerFromSelectedPage()
            }
        }
        syncVideoPlayerFromSelectedPage()
        statusMessage = "Učitan video: \(url.lastPathComponent)"
    }

    func toggleVideoPlayback() {
        guard hasSelectedVideoFile else { return }
        syncVideoPlayerFromSelectedPage()
        guard let player = activeVideoPlayer else { return }
        if isActiveVideoPlaying {
            player.pause()
            isActiveVideoPlaying = false
        } else {
            player.play()
            isActiveVideoPlaying = true
        }
    }

    func restartVideoPlayback() {
        guard hasSelectedVideoFile else { return }
        syncVideoPlayerFromSelectedPage()
        guard let player = activeVideoPlayer else { return }
        let start = max(selectedPage?.videoTrimStartSeconds ?? 0, 0)
        player.seek(to: CMTime(seconds: start, preferredTimescale: 600))
        if isActiveVideoPlaying {
            player.play()
        }
    }

    func exportAppPreviewVideo() {
        guard let page = selectedPage,
              page.contentMode == .video,
              let videoURL = selectedVideoURL,
              FileManager.default.fileExists(atPath: videoURL.path) else {
            statusMessage = "Nema dostupnog video fajla za export."
            return
        }
        let resolvedPage = pageResolvedForActiveLanguage(page)

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.movie]
        let baseName = exportNamingService.sanitizeName(page.name)
        panel.nameFieldStringValue = "\(baseName)-preview.mov"

        guard panel.runModal() == .OK, let rawOutputURL = panel.url else {
            statusMessage = "Export cancelled"
            return
        }
        let outputURL = FileAccessHelper.ensureFileExtension(rawOutputURL, requiredExtension: "mov")

        let maxDuration = selectedVideoDurationSeconds
        let start = min(max(page.videoTrimStartSeconds, 0), maxDuration)
        let endCandidate = page.videoTrimEndSeconds ?? maxDuration
        let end = min(max(endCandidate, start), maxDuration)
        let muted = page.videoMuteAudio

        Task {
            do {
                try await FileAccessHelper.withSecurityScopedAccess(outputURL) {
                    try await exportService.exportAppPreviewVideo(
                        page: resolvedPage,
                        sourceVideoURL: videoURL,
                        to: outputURL,
                        startTimeSeconds: start,
                        endTimeSeconds: end,
                        muteAudio: muted
                    )
                }
                await MainActor.run {
                    self.latestExportReport = ExportReport(
                        exportType: .video,
                        outputFolderPath: outputURL.deletingLastPathComponent().path,
                        exportedFiles: [
                            ExportedFileInfo(
                                fileName: outputURL.lastPathComponent,
                                filePath: outputURL.path,
                                setName: self.selectedSet?.name,
                                pageName: resolvedPage.name,
                                devicePresetName: resolvedPage.devicePreset.displayName,
                                width: Int(resolvedPage.devicePreset.size.width),
                                height: Int(resolvedPage.devicePreset.size.height),
                                language: resolvedPage.activeLanguage.localeCode,
                                fileType: .mov
                            )
                        ]
                    )
                    self.statusMessage = "App Preview video uspešno eksportovan."
                }
            } catch {
                await MainActor.run {
                    self.statusMessage = "Video export nije uspeo: \(error.localizedDescription)"
                }
            }
        }
    }

    func fitImageToWidth() {
        guard let page = selectedPage, let image = importedImage else { return }
        let imageAspect = safeAspect(width: image.size.width, height: image.size.height)
        let canvasAspect = safeAspect(width: page.devicePreset.size.width, height: page.devicePreset.size.height)
        let targetScale = imageAspect < canvasAspect ? canvasAspect / imageAspect : 1
        updateSelectedPage { selected in
            selected.imageScale = min(max(targetScale, UIConstants.minImageScale.double), UIConstants.maxImageScale.double)
        }
        statusMessage = "Slika je prilagođena širini."
    }

    func fitImageToHeight() {
        guard let page = selectedPage, let image = importedImage else { return }
        let imageAspect = safeAspect(width: image.size.width, height: image.size.height)
        let canvasAspect = safeAspect(width: page.devicePreset.size.width, height: page.devicePreset.size.height)
        let targetScale = imageAspect > canvasAspect ? imageAspect / canvasAspect : 1
        updateSelectedPage { selected in
            selected.imageScale = min(max(targetScale, UIConstants.minImageScale.double), UIConstants.maxImageScale.double)
        }
        statusMessage = "Slika je prilagođena visini."
    }

    func centerImage() {
        updateSelectedPage { selected in
            selected.imageOffsetX = 0
            selected.imageOffsetY = 0
        }
        statusMessage = "Slika je centrirana."
    }

    func resetImageTransform() {
        updateSelectedPage { selected in
            selected.imageScale = 1
            selected.imageOffsetX = 0
            selected.imageOffsetY = 0
        }
        statusMessage = "Transformacije slike su resetovane."
    }

    func exportPNG() {
        guard selectedSet != nil else {
            statusMessage = "Export failed: no selected set"
            return
        }
        guard let page = selectedPage else {
            statusMessage = "Export failed: no selected page"
            return
        }
        let resolvedPage = pageResolvedForActiveLanguage(page)

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        let fileName = exportNamingService.fileName(for: resolvedPage, index: 0, profile: selectedExportProfile)
        panel.nameFieldStringValue = fileName

        guard panel.runModal() == .OK, let rawURL = panel.url else {
            statusMessage = "Export cancelled"
            return
        }
        let url = FileAccessHelper.ensureFileExtension(rawURL, requiredExtension: "png")

        do {
            try FileAccessHelper.withSecurityScopedAccess(url) {
                try exportService.exportPNG(page: resolvedPage, image: importedImage, to: url)
            }
            latestExportReport = ExportReport(
                exportType: .selectedPage,
                outputFolderPath: url.deletingLastPathComponent().path,
                exportedFiles: [
                    ExportedFileInfo(
                        fileName: url.lastPathComponent,
                        filePath: url.path,
                        setName: selectedSet?.name,
                        pageName: resolvedPage.name,
                        devicePresetName: resolvedPage.devicePreset.displayName,
                        width: Int(resolvedPage.devicePreset.size.width),
                        height: Int(resolvedPage.devicePreset.size.height),
                        language: resolvedPage.activeLanguage.localeCode,
                        fileType: .png
                    )
                ]
            )
            statusMessage = "Export completed"
        } catch {
            statusMessage = (error as? LocalizedError)?.errorDescription ?? "Export failed: could not write file"
        }
    }

    func exportAllPages() {
        runValidation()
        exportAllPagesUsingProfile()
    }

    func exportAllPagesUsingProfile() {
        guard let set = selectedSet else {
            statusMessage = "Export failed: no selected set"
            return
        }
        guard !set.pages.isEmpty else {
            statusMessage = "Export failed: selected set has no pages"
            return
        }

        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Export Set Here"

        guard panel.runModal() == .OK, let folderURL = panel.url else {
            statusMessage = "Export cancelled"
            return
        }

        do {
            let (reportFiles, warnings, targetFolder) = try FileAccessHelper.withSecurityScopedAccess(folderURL) {
                try FileAccessHelper.verifyWritableDirectoryByTempFile(folderURL)
                let targetFolder = exportNamingService.folderURL(for: set, rootFolderURL: folderURL, profile: selectedExportProfile)
                try FileManager.default.createDirectory(at: targetFolder, withIntermediateDirectories: true)
                var reportFiles: [ExportedFileInfo] = []
                var warnings: [String] = []

                for (index, page) in set.pages.enumerated() {
                    let image = imageForPage(page)
                    if page.contentMode == .screenshot && image == nil {
                        warnings.append("Nedostaje screenshot za stranicu '\(page.name)'. Exportovan je placeholder bez slike.")
                    }
                    let resolvedPage = pageResolvedForActiveLanguage(page)
                    let presetFolder = exportNamingService.presetFolderURL(for: resolvedPage, parentFolderURL: targetFolder)
                    try FileManager.default.createDirectory(at: presetFolder, withIntermediateDirectories: true)
                    let fileName = exportNamingService.fileName(for: resolvedPage, index: index, profile: selectedExportProfile)
                    let outputURL = exportNamingService.makeNonOverwritingURL(fileName: fileName, in: presetFolder)
                    try exportService.exportPNG(page: resolvedPage, image: image, to: outputURL)
                    reportFiles.append(
                        ExportedFileInfo(
                            fileName: outputURL.lastPathComponent,
                            filePath: outputURL.path,
                            setName: set.name,
                            pageName: resolvedPage.name,
                            devicePresetName: resolvedPage.devicePreset.displayName,
                            width: Int(resolvedPage.devicePreset.size.width),
                            height: Int(resolvedPage.devicePreset.size.height),
                            language: resolvedPage.activeLanguage.localeCode,
                            fileType: .png
                        )
                    )
                }
                return (reportFiles, warnings, targetFolder)
            }
            latestExportReport = ExportReport(
                exportType: .selectedSet,
                outputFolderPath: targetFolder.path,
                exportedFiles: reportFiles,
                warnings: warnings
            )
            statusMessage = "Exportovan je ceo set (\(set.pages.count) stranica)."
        } catch {
            statusMessage = "Export seta nije uspeo: \(error.localizedDescription)"
        }
    }

    func exportAllSets() {
        runValidation()
        exportAllSetsUsingProfile()
    }

    func exportAllSetsUsingProfile() {
        guard !sets.isEmpty else {
            statusMessage = "Export failed: no sets in project"
            return
        }

        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Export All Sets Here"

        guard panel.runModal() == .OK, let rootFolderURL = panel.url else {
            statusMessage = "Export cancelled"
            return
        }

        do {
            let (reportFiles, warnings) = try FileAccessHelper.withSecurityScopedAccess(rootFolderURL) {
                try FileAccessHelper.verifyWritableDirectoryByTempFile(rootFolderURL)
                var reportFiles: [ExportedFileInfo] = []
                var warnings: [String] = []
                for set in sets {
                    let setFolder = exportNamingService.folderURL(for: set, rootFolderURL: rootFolderURL, profile: selectedExportProfile)
                    try FileManager.default.createDirectory(at: setFolder, withIntermediateDirectories: true)

                    for (index, page) in set.pages.enumerated() {
                        let image = imageForPage(page)
                        if page.contentMode == .screenshot && image == nil {
                            warnings.append("Nedostaje screenshot za set '\(set.name)', stranicu '\(page.name)'. Exportovan je placeholder bez slike.")
                        }
                        let resolvedPage = pageResolvedForActiveLanguage(page)
                        let presetFolder = exportNamingService.presetFolderURL(for: resolvedPage, parentFolderURL: setFolder)
                        try FileManager.default.createDirectory(at: presetFolder, withIntermediateDirectories: true)
                        let fileName = exportNamingService.fileName(for: resolvedPage, index: index, profile: selectedExportProfile)
                        let outputURL = exportNamingService.makeNonOverwritingURL(fileName: fileName, in: presetFolder)
                        try exportService.exportPNG(page: resolvedPage, image: image, to: outputURL)
                        reportFiles.append(
                            ExportedFileInfo(
                                fileName: outputURL.lastPathComponent,
                                filePath: outputURL.path,
                                setName: set.name,
                                pageName: resolvedPage.name,
                                devicePresetName: resolvedPage.devicePreset.displayName,
                                width: Int(resolvedPage.devicePreset.size.width),
                                height: Int(resolvedPage.devicePreset.size.height),
                                language: resolvedPage.activeLanguage.localeCode,
                                fileType: .png
                            )
                        )
                    }
                }
                return (reportFiles, warnings)
            }
            latestExportReport = ExportReport(
                exportType: .allSets,
                outputFolderPath: rootFolderURL.path,
                exportedFiles: reportFiles,
                warnings: warnings
            )
            statusMessage = "Exportovani su svi setovi (\(sets.count))."
        } catch {
            statusMessage = "Export svih setova nije uspeo: \(error.localizedDescription)"
        }
    }

    func revealLatestExportFolderInFinder() {
        guard let report = latestExportReport else { return }
        NSWorkspace.shared.open(URL(fileURLWithPath: report.outputFolderPath))
    }

    func copyLatestExportReportSummary() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(latestExportReportSummary, forType: .string)
        statusMessage = "Export report summary kopiran."
    }

    // MARK: - Persistence

    func newProject() {
        confirmDiscardOrSaveIfNeeded {
            guard let projectName = self.promptForNewProjectName() else {
                self.statusMessage = "Kreiranje projekta je otkazano."
                return
            }
            self.createNewProject(named: projectName, preset: nil, contentMode: nil)
        }
    }

    func newProject(named projectName: String, preset: DevicePreset, contentMode: PageContentMode) {
        confirmDiscardOrSaveIfNeeded {
            self.createNewProject(named: projectName, preset: preset, contentMode: contentMode)
        }
    }

    private func createNewProject(named projectName: String, preset: DevicePreset?, contentMode: PageContentMode?) {
            self.suppressAutosave = true
            self.suppressDirtyTracking = true
            defer {
                self.suppressAutosave = false
                self.suppressDirtyTracking = false
            }
            self.apply(project: .default)
            self.updateSelectedSet { set in
                let sanitized = self.sanitizeSetName(projectName)
                set.name = sanitized
                set.appName = sanitized
            }
            if let preset {
                self.updateSelectedPage { page in
                    page.devicePreset = preset
                }
            }
            if let contentMode {
                self.updateSelectedPage { page in
                    page.contentMode = contentMode
                    if contentMode == .screenshot {
                        page.videoFilePath = nil
                        page.videoTrimStartSeconds = 0
                        page.videoTrimEndSeconds = nil
                    }
                }
                self.syncVideoPlayerFromSelectedPage()
            }
            let didSaveToDisk = self.promptForInitialSaveLocation(projectName: projectName)
            self.lastModifiedDate = Date()
            if didSaveToDisk {
                self.hasUnsavedChanges = false
                self.statusMessage = "Kreiran je novi projekat i sačuvan na izabranu lokaciju."
            } else {
                self.currentProjectURL = nil
                self.hasUnsavedChanges = true
                self.lastSavedDate = nil
                self.statusMessage = "Kreiran je novi projekat. Još nije sačuvan na disk."
            }
    }

    func openProject() {
        confirmDiscardOrSaveIfNeeded {
            self.loadProject()
        }
    }

    func saveProject() {
        if let currentProjectURL {
            do {
                try projectStorageService.save(project: makeProject(), to: currentProjectURL)
                addRecentProjectURL(currentProjectURL)
                hasUnsavedChanges = false
                lastSavedDate = Date()
                statusMessage = "Projekat sačuvan."
            } catch {
                statusMessage = "Čuvanje projekta nije uspelo: \(error.localizedDescription)"
            }
            return
        }
        saveProjectAs()
    }

    func saveProjectAs() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "launchframe") ?? .json]
        panel.nameFieldStringValue = "launchframe-project.launchframe"

        guard panel.runModal() == .OK, let rawURL = panel.url else {
            statusMessage = "Save cancelled"
            return
        }
        let url = FileAccessHelper.ensureFileExtension(rawURL, requiredExtension: "launchframe")

        do {
            try FileAccessHelper.withSecurityScopedAccess(url) {
                try projectStorageService.save(project: makeProject(), to: url)
            }
            currentProjectURL = url
            addRecentProjectURL(url)
            hasUnsavedChanges = false
            lastSavedDate = Date()
            statusMessage = "Projekat sačuvan."
        } catch {
            statusMessage = "Čuvanje projekta nije uspelo: \(error.localizedDescription)"
        }
    }

    func loadProject() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "launchframe") ?? .json]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false

        guard panel.runModal() == .OK, let url = panel.url else {
            statusMessage = "Open cancelled"
            return
        }

        openRecentProjectWithoutConfirmation(url)
    }

    func openRecentProject(_ url: URL) {
        confirmDiscardOrSaveIfNeeded {
            self.openRecentProjectWithoutConfirmation(url)
        }
    }

    private func openRecentProjectWithoutConfirmation(_ url: URL) {
        guard FileManager.default.fileExists(atPath: url.path) else {
            removeRecentProjectURL(url)
            statusMessage = "Recent project fajl više ne postoji i uklonjen je iz liste."
            return
        }
        do {
            suppressAutosave = true
            suppressDirtyTracking = true
            let project = try FileAccessHelper.withSecurityScopedAccess(url) {
                try projectStorageService.loadProject(from: url)
            }
            apply(project: project)
            currentProjectURL = url
            addRecentProjectURL(url)
            hasUnsavedChanges = false
            lastSavedDate = Date()
            lastModifiedDate = Date()
            statusMessage = "Projekat učitan."
        } catch {
            statusMessage = "Učitavanje projekta nije uspelo: \(error.localizedDescription)"
        }
        suppressAutosave = false
        suppressDirtyTracking = false
    }

    // MARK: - Template

    func applyTemplate(_ template: TemplateStyle) {
        updateSelectedPage { page in
            page.backgroundColor = CodableColor(color: template.backgroundColor)
            page.gradientSecondColor = template.gradientSecondColor.map { CodableColor(color: $0) }
            page.useGradientBackground = template.useGradientBackground
            page.titleColor = CodableColor(color: template.titleColor)
            page.subtitleColor = CodableColor(color: template.subtitleColor)
            page.titleFontSize = template.titleFontSize
            page.subtitleFontSize = template.subtitleFontSize
            page.titleWeight = template.titleWeight
            page.subtitleWeight = template.subtitleWeight
            page.titleYOffset = template.titleYOffset
            page.subtitleYOffset = template.subtitleYOffset
            page.imageScale = template.defaultImageScale
            page.imageOffsetX = template.defaultImageOffsetX
            page.imageOffsetY = template.defaultImageOffsetY
            if let titleFontName = template.titleFontName {
                page.titleFontName = titleFontName
            }
            if let subtitleFontName = template.subtitleFontName {
                page.subtitleFontName = subtitleFontName
            }
            page.selectedTemplateName = template.id
        }
        selectedTemplateID = template.id
        statusMessage = "Template primenjen: \(template.displayName)"
    }

    func applyColorPreset(_ preset: ColorPreset) {
        updateSelectedPage { page in
            page.backgroundColor = CodableColor(color: preset.backgroundColor)
            page.gradientSecondColor = preset.gradientSecondColor.map { CodableColor(color: $0) }
            page.useGradientBackground = preset.useGradientBackground
            page.titleColor = CodableColor(color: preset.titleColor)
            page.subtitleColor = CodableColor(color: preset.subtitleColor)
            page.selectedColorPresetID = preset.id
        }
        selectedColorPresetID = preset.id
        statusMessage = "Color preset primenjen: \(preset.displayName)"
    }

    func applyTextPreset(_ preset: TextPreset) {
        updateSelectedPage { page in
            upsertLocalizedCopy(
                in: &page,
                language: page.activeLanguage,
                titleText: preset.titleText,
                subtitleText: preset.subtitleText
            )
            page.selectedTextPresetID = preset.id
        }
        selectedTextPresetCategory = preset.category
        selectedTextPresetID = preset.id
        statusMessage = "Text preset primenjen: \(preset.displayName)"
    }

    func applyRandomTextPresetInSelectedCategory() {
        let candidates = filteredTextPresets
        guard !candidates.isEmpty else { return }
        let preset = candidates.randomElement() ?? candidates[0]
        applyTextPreset(preset)
    }

    func addOrUpdateActiveLocalizedCopy() {
        updateSelectedPage { page in
            let currentTitle = localizedCopy(for: page, language: page.activeLanguage)?.titleText ?? page.titleText
            let currentSubtitle = localizedCopy(for: page, language: page.activeLanguage)?.subtitleText ?? page.subtitleText
            upsertLocalizedCopy(
                in: &page,
                language: page.activeLanguage,
                titleText: currentTitle,
                subtitleText: currentSubtitle
            )
        }
        statusMessage = "Lokalizovani copy ažuriran za \(activeLanguageDisplayName)."
    }

    func createActiveCopyFromCurrentText() {
        updateSelectedPage { page in
            ensureLocalizedCopy(for: page.activeLanguage, in: &page)
            upsertLocalizedCopy(
                in: &page,
                language: page.activeLanguage,
                titleText: page.titleText,
                subtitleText: page.subtitleText
            )
        }
        statusMessage = "Kreiran je copy iz fallback teksta za \(activeLanguageDisplayName)."
    }

    func resetActiveLanguageCopy() {
        updateSelectedPage { page in
            page.localizedCopies.removeAll { $0.language == page.activeLanguage }
        }
        selectedTextPresetID = ""
        statusMessage = "Resetovan je aktivni jezik na fallback tekst."
    }

    // MARK: - Validation

    func runValidation() {
        let project = makeProject()
        validationIssuesForProject = validationService.validateProject(
            project,
            selectedExportProfileID: selectedExportProfileID
        )

        if let set = selectedSet {
            validationIssuesForSelectedSet = validationService.validateSet(
                set,
                selectedExportProfileID: selectedExportProfileID
            )
        } else {
            validationIssuesForSelectedSet = []
        }
    }

    // MARK: - Bindings for UI

    var selectedAppProfileNameBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.displayName ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.displayName = self.sanitizeSetName(value) }
            }
        )
    }

    var selectedAppProfileAppNameBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.appName ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.appName = self.sanitizeSetName(value) }
            }
        )
    }

    var selectedAppProfileColorPresetIDBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.defaultColorPresetID ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.defaultColorPresetID = value.isEmpty ? nil : value }
            }
        )
    }

    var selectedAppProfileTemplateIDBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.defaultTemplateID ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.defaultTemplateID = value.isEmpty ? nil : value }
            }
        )
    }

    var selectedAppProfileExportProfileIDBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.defaultExportProfileID ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.defaultExportProfileID = value.isEmpty ? nil : value }
            }
        )
    }

    var selectedAppProfileTextCategoryBinding: Binding<TextPresetCategory?> {
        Binding(
            get: { self.selectedAppProfile?.defaultTextPresetCategory },
            set: { value in
                self.updateSelectedAppProfile { $0.defaultTextPresetCategory = value }
            }
        )
    }

    var selectedAppProfileTargetPlatformsBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.defaultTargetPlatforms.joined(separator: ", ") ?? "" },
            set: { value in
                let platforms = value
                    .split(separator: ",")
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                self.updateSelectedAppProfile { $0.defaultTargetPlatforms = platforms.isEmpty ? ["iPhone"] : platforms }
            }
        )
    }

    var selectedAppProfileExportFolderHintBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.exportFolderHint ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.exportFolderHint = value.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty }
            }
        )
    }

    var selectedAppProfileNotesBinding: Binding<String> {
        Binding(
            get: { self.selectedAppProfile?.notes ?? "" },
            set: { value in
                self.updateSelectedAppProfile { $0.notes = value.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty }
            }
        )
    }

    var selectedSetNameBinding: Binding<String> {
        Binding(
            get: { self.selectedSet?.name ?? "" },
            set: { self.renameSelectedSet(to: $0) }
        )
    }

    var selectedSetAppNameBinding: Binding<String> {
        Binding(
            get: { self.selectedSet?.appName ?? "" },
            set: { value in
                self.updateSelectedSet { $0.appName = self.sanitizeSetName(value) }
            }
        )
    }

    var selectedSetPlatformBinding: Binding<String> {
        Binding(
            get: { self.selectedSet?.targetPlatformLabel ?? "" },
            set: { value in
                self.updateSelectedSet { $0.targetPlatformLabel = self.sanitizeSetName(value) }
            }
        )
    }

    var selectedPageNameBinding: Binding<String> {
        Binding(
            get: { self.selectedPage?.name ?? "" },
            set: { self.renameSelectedPage(to: $0) }
        )
    }

    var selectedPresetBinding: Binding<DevicePreset> {
        Binding(
            get: { self.selectedPage?.devicePreset ?? .iphone69Portrait },
            set: { value in
                self.updateSelectedPage { $0.devicePreset = value }
            }
        )
    }

    var titleTextBinding: Binding<String> {
        Binding(
            get: { self.activeLocalizedTitleText },
            set: { value in
                self.updateSelectedPage {
                    self.upsertLocalizedCopy(
                        in: &$0,
                        language: $0.activeLanguage,
                        titleText: value,
                        subtitleText: self.localizedCopy(for: $0, language: $0.activeLanguage)?.subtitleText ?? $0.subtitleText
                    )
                    $0.selectedTextPresetID = nil
                }
                self.selectedTextPresetID = ""
            }
        )
    }

    var subtitleTextBinding: Binding<String> {
        Binding(
            get: { self.activeLocalizedSubtitleText },
            set: { value in
                self.updateSelectedPage {
                    self.upsertLocalizedCopy(
                        in: &$0,
                        language: $0.activeLanguage,
                        titleText: self.localizedCopy(for: $0, language: $0.activeLanguage)?.titleText ?? $0.titleText,
                        subtitleText: value
                    )
                    $0.selectedTextPresetID = nil
                }
                self.selectedTextPresetID = ""
            }
        )
    }

    var localizedTitleBinding: Binding<String> {
        titleTextBinding
    }

    var localizedSubtitleBinding: Binding<String> {
        subtitleTextBinding
    }

    var activeLanguageBinding: Binding<LocalizationLanguage> {
        Binding(
            get: { self.selectedPage?.activeLanguage ?? .english },
            set: { language in
                self.updateSelectedPage { $0.activeLanguage = language }
            }
        )
    }

    var backgroundColorBinding: Binding<Color> {
        Binding(
            get: { self.selectedPage?.backgroundColor.swiftUIColor ?? .blue },
            set: { value in
                self.updateSelectedPage { $0.backgroundColor = CodableColor(color: value) }
            }
        )
    }

    var gradientBinding: Binding<Bool> {
        Binding(
            get: { self.selectedPage?.useGradientBackground ?? false },
            set: { value in
                self.updateSelectedPage { $0.useGradientBackground = value }
            }
        )
    }

    var gradientSecondColorBinding: Binding<Color> {
        Binding(
            get: {
                self.selectedPage?.gradientSecondColor?.swiftUIColor ??
                self.selectedPage?.backgroundColor.swiftUIColor.opacity(0.6) ??
                .blue.opacity(0.6)
            },
            set: { value in
                self.updateSelectedPage { $0.gradientSecondColor = CodableColor(color: value) }
            }
        )
    }

    var gradientDirectionBinding: Binding<GradientDirection> {
        Binding(
            get: { self.selectedPage?.gradientDirection ?? .topLeftToBottomRight },
            set: { value in
                self.updateSelectedPage { $0.gradientDirection = value }
            }
        )
    }

    var imageScaleBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.imageScale ?? 1) },
            set: { value in
                self.updateSelectedPage { $0.imageScale = value.double }
            }
        )
    }

    var imageOffsetXBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.imageOffsetX ?? 0) },
            set: { value in
                self.updateSelectedPage { $0.imageOffsetX = value.double }
            }
        )
    }

    var imageOffsetYBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.imageOffsetY ?? 0) },
            set: { value in
                self.updateSelectedPage { $0.imageOffsetY = value.double }
            }
        )
    }

    var frameEnabledBinding: Binding<Bool> {
        Binding(
            get: { self.selectedPage?.frameEnabled ?? false },
            set: { value in
                self.updateSelectedPage { $0.frameEnabled = value }
            }
        )
    }

    var frameStyleIDBinding: Binding<String> {
        Binding(
            get: { self.selectedPage?.manualFrameStyleID ?? self.selectedPage?.frameStyleID ?? DeviceFrameStyle.none.id },
            set: { value in
                let style = DeviceFrameStyle.style(for: value)
                self.updateSelectedPage { page in
                    page.manualFrameStyleID = value
                    page.frameStyleID = value // legacy compatibility snapshot
                    page.frameScale = style.defaultScale
                    page.frameCornerRadius = style.defaultCornerRadius
                    if style.isNone {
                        page.frameEnabled = false
                    }
                }
            }
        )
    }

    var autoMatchFrameEnabledBinding: Binding<Bool> {
        Binding(
            get: { self.selectedPage?.autoMatchFrameEnabled ?? false },
            set: { value in
                self.updateSelectedPage { $0.autoMatchFrameEnabled = value }
            }
        )
    }

    var frameScaleBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.frameScale ?? 1) },
            set: { value in
                self.updateSelectedPage { $0.frameScale = value.double }
            }
        )
    }

    var frameShadowBinding: Binding<Bool> {
        Binding(
            get: { self.selectedPage?.frameShadowEnabled ?? true },
            set: { value in
                self.updateSelectedPage { $0.frameShadowEnabled = value }
            }
        )
    }

    var frameCornerRadiusBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.frameCornerRadius ?? DeviceFrameStyle.none.defaultCornerRadius) },
            set: { value in
                self.updateSelectedPage { $0.frameCornerRadius = value.double }
            }
        )
    }

    var titleFontNameBinding: Binding<String> {
        Binding(
            get: { self.selectedPage?.titleFontName ?? "System" },
            set: { value in
                self.updateSelectedPage { $0.titleFontName = value }
            }
        )
    }

    var subtitleFontNameBinding: Binding<String> {
        Binding(
            get: { self.selectedPage?.subtitleFontName ?? "System" },
            set: { value in
                self.updateSelectedPage { $0.subtitleFontName = value }
            }
        )
    }

    var titleFontSizeBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.titleFontSize ?? TemplateStyle.defaultStyle.titleFontSize) },
            set: { value in
                self.updateSelectedPage { $0.titleFontSize = value.double }
            }
        )
    }

    var subtitleFontSizeBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.subtitleFontSize ?? TemplateStyle.defaultStyle.subtitleFontSize) },
            set: { value in
                self.updateSelectedPage { $0.subtitleFontSize = value.double }
            }
        )
    }

    var titleColorBinding: Binding<Color> {
        Binding(
            get: { self.selectedPage?.titleColor.swiftUIColor ?? .white },
            set: { value in
                self.updateSelectedPage { $0.titleColor = CodableColor(color: value) }
            }
        )
    }

    var subtitleColorBinding: Binding<Color> {
        Binding(
            get: { self.selectedPage?.subtitleColor.swiftUIColor ?? .white.opacity(0.9) },
            set: { value in
                self.updateSelectedPage { $0.subtitleColor = CodableColor(color: value) }
            }
        )
    }

    var titleWeightBinding: Binding<TemplateFontWeight> {
        Binding(
            get: { self.selectedPage?.titleWeight ?? .bold },
            set: { value in
                self.updateSelectedPage { $0.titleWeight = value }
            }
        )
    }

    var subtitleWeightBinding: Binding<TemplateFontWeight> {
        Binding(
            get: { self.selectedPage?.subtitleWeight ?? .medium },
            set: { value in
                self.updateSelectedPage { $0.subtitleWeight = value }
            }
        )
    }

    var titleYOffsetBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.titleYOffset ?? 0) },
            set: { value in
                self.updateSelectedPage { $0.titleYOffset = value.double }
            }
        )
    }

    var subtitleYOffsetBinding: Binding<CGFloat> {
        Binding(
            get: { CGFloat(self.selectedPage?.subtitleYOffset ?? 0) },
            set: { value in
                self.updateSelectedPage { $0.subtitleYOffset = value.double }
            }
        )
    }

    var contentModeBinding: Binding<PageContentMode> {
        Binding(
            get: { self.selectedPage?.contentMode ?? .screenshot },
            set: { value in
                self.updateSelectedPage { $0.contentMode = value }
                self.syncVideoPlayerFromSelectedPage()
            }
        )
    }

    var videoTrimStartBinding: Binding<Double> {
        Binding(
            get: { self.selectedPage?.videoTrimStartSeconds ?? 0 },
            set: { newValue in
                self.updateSelectedPage { page in
                    let maxEnd = page.videoTrimEndSeconds ?? newValue
                    page.videoTrimStartSeconds = max(0, min(newValue, maxEnd))
                }
            }
        )
    }

    var videoTrimEndBinding: Binding<Double> {
        Binding(
            get: {
                guard let page = self.selectedPage else { return 0 }
                return page.videoTrimEndSeconds ?? max(page.videoTrimStartSeconds, 0)
            },
            set: { newValue in
                self.updateSelectedPage { page in
                    let clamped = max(newValue, page.videoTrimStartSeconds)
                    page.videoTrimEndSeconds = clamped
                }
            }
        )
    }

    var videoMuteAudioBinding: Binding<Bool> {
        Binding(
            get: { self.selectedPage?.videoMuteAudio ?? false },
            set: { value in
                self.updateSelectedPage { $0.videoMuteAudio = value }
            }
        )
    }

    // MARK: - Internal Helpers

    private var selectedSetIndex: Int? {
        guard let selectedSetID else { return nil }
        return sets.firstIndex(where: { $0.id == selectedSetID })
    }

    private var selectedPageIndex: Int? {
        guard let selectedPageID else { return nil }
        return pagesInSelectedSet.firstIndex(where: { $0.id == selectedPageID })
    }

    private func ensureSelectedPageExists() {
        updateSelectedSet { set in
            if set.pages.isEmpty {
                let page = ScreenshotPage.makeDefault(index: 1)
                set.pages = [page]
                set.selectedPageID = page.id
            } else if let selectedPageID = set.selectedPageID,
                      !set.pages.contains(where: { $0.id == selectedPageID }) {
                set.selectedPageID = set.pages.first?.id
            } else if set.selectedPageID == nil {
                set.selectedPageID = set.pages.first?.id
            }
        }
    }

    private func makeProject() -> LaunchFrameProject {
        LaunchFrameProject(
            sets: sets,
            selectedSetID: selectedSetID,
            appProfiles: appProfiles,
            selectedAppProfileID: selectedAppProfileID
        )
    }

    private func apply(project: LaunchFrameProject) {
        sets = project.sets.isEmpty ? [ScreenshotSet.makeDefault(index: 1)] : project.sets
        selectedSetID = project.selectedSetID ?? sets.first?.id
        appProfiles = project.appProfiles.isEmpty ? AppProfile.defaults : project.appProfiles
        selectedAppProfileID = project.selectedAppProfileID ?? appProfiles.first?.id

        if let selectedSetID, !sets.contains(where: { $0.id == selectedSetID }) {
            self.selectedSetID = sets.first?.id
        }
        if let selectedAppProfileID, !appProfiles.contains(where: { $0.id == selectedAppProfileID }) {
            self.selectedAppProfileID = appProfiles.first?.id
        }

        ensureSelectedPageExists()
        rebuildImageCache()
        playerCache.removeAll()
        syncTemplateSelectionFromPage()
        syncVideoPlayerFromSelectedPage()
        runValidation()
    }

    private func updateSelectedSet(_ mutator: (inout ScreenshotSet) -> Void) {
        guard let index = selectedSetIndex else { return }
        mutator(&sets[index])
    }

    private func updateSelectedAppProfile(_ mutator: (inout AppProfile) -> Void) {
        guard let selectedID = selectedAppProfileID,
              let index = appProfiles.firstIndex(where: { $0.id == selectedID }) else { return }
        mutator(&appProfiles[index])
    }

    private func updateSelectedPage(_ mutator: (inout ScreenshotPage) -> Void) {
        guard let setIndex = selectedSetIndex,
              let pageID = sets[setIndex].selectedPageID,
              let pageIndex = sets[setIndex].pages.firstIndex(where: { $0.id == pageID }) else {
            return
        }
        mutator(&sets[setIndex].pages[pageIndex])
    }

    private func setImage(_ image: NSImage, pngData: Data) {
        updateSelectedPage { page in
            page.screenshotPNGData = pngData
        }
        guard let pageID = selectedPageID else { return }
        imageCache[pageID] = image
    }

    private func imageForPage(_ page: ScreenshotPage) -> NSImage? {
        if let cached = imageCache[page.id] {
            return cached
        }
        guard let data = page.screenshotPNGData else { return nil }
        let decoded = imageImportService.imageFromPNGData(data)
        if let decoded {
            imageCache[page.id] = decoded
        }
        return decoded
    }

    private func localizedCopy(for page: ScreenshotPage, language: LocalizationLanguage) -> LocalizedCopy? {
        page.localizedCopies.first(where: { $0.language == language })
    }

    func ensureLocalizedCopy(for language: LocalizationLanguage) {
        updateSelectedPage { page in
            ensureLocalizedCopy(for: language, in: &page)
        }
    }

    private func ensureLocalizedCopy(for language: LocalizationLanguage, in page: inout ScreenshotPage) {
        guard localizedCopy(for: page, language: language) == nil else { return }
        page.localizedCopies.append(
            LocalizedCopy(
                language: language,
                titleText: page.titleText,
                subtitleText: page.subtitleText
            )
        )
    }

    private func upsertLocalizedCopy(
        in page: inout ScreenshotPage,
        language: LocalizationLanguage,
        titleText: String,
        subtitleText: String
    ) {
        if let index = page.localizedCopies.firstIndex(where: { $0.language == language }) {
            page.localizedCopies[index].titleText = titleText
            page.localizedCopies[index].subtitleText = subtitleText
        } else {
            page.localizedCopies.append(
                LocalizedCopy(
                    language: language,
                    titleText: titleText,
                    subtitleText: subtitleText
                )
            )
        }
    }

    private func pageResolvedForActiveLanguage(_ page: ScreenshotPage) -> ScreenshotPage {
        var resolved = page
        if let localized = localizedCopy(for: page, language: page.activeLanguage) {
            resolved.titleText = localized.titleText
            resolved.subtitleText = localized.subtitleText
        }
        return resolved
    }

    private func rebuildImageCache() {
        imageCache = sets.flatMap(\.pages).reduce(into: [:]) { cache, page in
            if let data = page.screenshotPNGData,
               let image = imageImportService.imageFromPNGData(data) {
                cache[page.id] = image
            }
        }
    }

    private func sanitizeSetName(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Untitled Set" : trimmed
    }

    private func sanitizePageName(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Untitled Screen" : trimmed
    }

    private func syncTemplateSelectionFromPage() {
        selectedTemplateID = selectedPage?.selectedTemplateName ?? TemplateStyle.defaultStyle.id
        selectedColorPresetID = selectedPage?.selectedColorPresetID ?? ColorPreset.defaultPreset.id
        if let presetID = selectedPage?.selectedTextPresetID,
           let preset = availableTextPresets.first(where: { $0.id == presetID }) {
            selectedTextPresetID = presetID
            selectedTextPresetCategory = preset.category
        } else {
            selectedTextPresetID = filteredTextPresets.first?.id ?? availableTextPresets.first?.id ?? ""
        }
        syncVideoPlayerFromSelectedPage()
    }

    private func setupAutosavePipeline() {
        let tracked: [AnyPublisher<Void, Never>] = [
            $sets.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            $selectedSetID.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            $appProfiles.dropFirst().map { _ in () }.eraseToAnyPublisher(),
            $selectedAppProfileID.dropFirst().map { _ in () }.eraseToAnyPublisher()
        ]

        Publishers.MergeMany(tracked)
            .sink { [weak self] in
                self?.markProjectModified()
            }
            .store(in: &cancellables)

        Publishers.MergeMany(tracked)
            .debounce(for: .seconds(1.5), scheduler: RunLoop.main)
            .sink { [weak self] in
                self?.autosaveCurrentProjectIfNeeded()
            }
            .store(in: &cancellables)
    }

    private func autosaveCurrentProjectIfNeeded() {
        guard autosaveEnabled, !suppressAutosave, let url = currentProjectURL else { return }
        do {
            try projectStorageService.save(project: makeProject(), to: url)
            hasUnsavedChanges = false
            lastSavedDate = Date()
        } catch {
            statusMessage = "Autosave neuspešan: \(error.localizedDescription)"
        }
    }

    private static func loadRecentProjectURLs() -> [URL] {
        let defaults = UserDefaults.standard
        let paths = defaults.stringArray(forKey: recentProjectsDefaultsKey) ?? []
        return paths.map { URL(fileURLWithPath: $0) }
    }

    private static func loadAppearancePreference() -> AppearancePreference {
        let stored = UserDefaults.standard.string(forKey: appearancePreferenceDefaultsKey)
        return AppearancePreference(rawValue: stored ?? "") ?? .auto
    }

    private func addRecentProjectURL(_ url: URL) {
        var updated = recentProjectURLs.filter { $0.path != url.path }
        updated.insert(url, at: 0)
        recentProjectURLs = Array(updated.prefix(10))
        UserDefaults.standard.set(recentProjectURLs.map(\.path), forKey: Self.recentProjectsDefaultsKey)
    }

    private func removeRecentProjectURL(_ url: URL) {
        recentProjectURLs.removeAll { $0.path == url.path }
        UserDefaults.standard.set(recentProjectURLs.map(\.path), forKey: Self.recentProjectsDefaultsKey)
    }

    private func markProjectModified() {
        guard !suppressDirtyTracking else { return }
        hasUnsavedChanges = true
        lastModifiedDate = Date()
    }

    private func confirmDiscardOrSaveIfNeeded(_ action: () -> Void) {
        guard hasUnsavedChanges else {
            action()
            return
        }

        let alert = NSAlert()
        alert.messageText = "Save changes before continuing?"
        alert.informativeText = "You have unsaved changes in the current project."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Don’t Save")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()
        switch response {
        case .alertFirstButtonReturn:
            if saveBeforeDestructiveAction() {
                action()
            }
        case .alertSecondButtonReturn:
            action()
        default:
            break
        }
    }

    private var isEditingTextField: Bool {
        guard let responder = NSApp.keyWindow?.firstResponder else { return false }
        return responder is NSTextView
    }

    private func saveBeforeDestructiveAction() -> Bool {
        if currentProjectURL != nil {
            saveProject()
            return !hasUnsavedChanges
        }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "launchframe") ?? .json]
        panel.nameFieldStringValue = "launchframe-project.launchframe"
        guard panel.runModal() == .OK, let rawURL = panel.url else {
            statusMessage = "Save cancelled"
            return false
        }
        let url = FileAccessHelper.ensureFileExtension(rawURL, requiredExtension: "launchframe")

        do {
            try FileAccessHelper.withSecurityScopedAccess(url) {
                try projectStorageService.save(project: makeProject(), to: url)
            }
            currentProjectURL = url
            addRecentProjectURL(url)
            hasUnsavedChanges = false
            lastSavedDate = Date()
            statusMessage = "Projekat sačuvan."
            return true
        } catch {
            statusMessage = "Čuvanje projekta nije uspelo: \(error.localizedDescription)"
            return false
        }
    }

    private func promptForNewProjectName() -> String? {
        let alert = NSAlert()
        alert.messageText = "Novi projekat"
        alert.informativeText = "Unesite ime projekta."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")

        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        input.placeholderString = "Untitled Project"
        input.stringValue = "Untitled Project"
        alert.accessoryView = input

        let response = alert.runModal()
        guard response == .alertFirstButtonReturn else { return nil }

        let trimmed = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Untitled Project" : trimmed
    }

    private func promptForInitialSaveLocation(projectName: String) -> Bool {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [UTType(filenameExtension: "launchframe") ?? .json]
        let suggested = sanitizeSetName(projectName)
            .replacingOccurrences(of: " ", with: "-")
            .lowercased()
        panel.nameFieldStringValue = "\(suggested).launchframe"
        panel.prompt = "Save Project"
        panel.title = "Choose where to save project"

        guard panel.runModal() == .OK, let rawURL = panel.url else {
            return false
        }

        let url = FileAccessHelper.ensureFileExtension(rawURL, requiredExtension: "launchframe")
        do {
            try FileAccessHelper.withSecurityScopedAccess(url) {
                try projectStorageService.save(project: makeProject(), to: url)
            }
            currentProjectURL = url
            addRecentProjectURL(url)
            lastSavedDate = Date()
            return true
        } catch {
            statusMessage = "Kreiranje projekta je uspelo, ali početno čuvanje nije uspelo: \(error.localizedDescription)"
            return false
        }
    }

    private func safeAspect(width: CGFloat, height: CGFloat) -> Double {
        guard width.isFinite, height.isFinite, height > 0 else { return 1 }
        return max(Double(width / height), 0.0001)
    }

    private func syncVideoPlayerFromSelectedPage() {
        if let current = activeVideoPlayer, current.rate > 0 {
            current.pause()
        }
        guard let page = selectedPage,
              page.contentMode == .video,
              let videoURL = selectedVideoURL,
              FileManager.default.fileExists(atPath: videoURL.path) else {
            activeVideoPlayer = nil
            isActiveVideoPlaying = false
            selectedVideoDurationSeconds = 0
            return
        }

        Task {
            let duration = await self.loadVideoDurationSeconds(for: videoURL)
            await MainActor.run {
                if self.selectedVideoURL?.path == videoURL.path {
                    self.selectedVideoDurationSeconds = duration
                }
            }
        }

        if let cached = playerCache[page.id] {
            activeVideoPlayer = cached
            isActiveVideoPlaying = cached.rate > 0
            return
        }

        let player = AVPlayer(url: videoURL)
        player.actionAtItemEnd = .pause
        let start = max(page.videoTrimStartSeconds, 0)
        player.seek(to: CMTime(seconds: start, preferredTimescale: 600))
        playerCache[page.id] = player
        activeVideoPlayer = player
        isActiveVideoPlaying = false
    }

    private func loadVideoDurationSeconds(for url: URL) async -> Double {
        let asset = AVURLAsset(url: url)
        do {
            let duration = try await asset.load(.duration).seconds
            guard duration.isFinite, duration > 0 else { return 0 }
            return duration
        } catch {
            return 0
        }
    }

    private func formatDuration(seconds: Double) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "00:00" }
        let total = Int(seconds.rounded())
        let mins = total / 60
        let secs = total % 60
        return String(format: "%02d:%02d", mins, secs)
    }

}

private extension CGFloat {
    var double: Double { Double(self) }
}

private extension String {
    var nilIfEmpty: String? {
        isEmpty ? nil : self
    }
}
