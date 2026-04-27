import XCTest
import AppKit
@testable import LaunchFrame

@MainActor
final class LaunchFrameSmokeTests: XCTestCase {
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func testLaunchFrameProjectEncodeDecodeRoundTrip() throws {
        let set = ScreenshotSet.makeDefault(index: 1)
        let profile = AppProfile.makeDefault(index: 1)
        let project = LaunchFrameProject(
            sets: [set],
            selectedSetID: set.id,
            appProfiles: [profile],
            selectedAppProfileID: profile.id
        )

        let data = try encoder.encode(project)
        let decoded = try decoder.decode(LaunchFrameProject.self, from: data)

        XCTAssertEqual(decoded.sets.count, 1)
        XCTAssertEqual(decoded.selectedSetID, set.id)
        XCTAssertEqual(decoded.appProfiles.count, 1)
        XCTAssertEqual(decoded.selectedAppProfileID, profile.id)
    }

    func testScreenshotSetEncodeDecodeRoundTrip() throws {
        let set = ScreenshotSet.makeDefault(index: 2)
        let data = try encoder.encode(set)
        let decoded = try decoder.decode(ScreenshotSet.self, from: data)

        XCTAssertEqual(decoded.name, set.name)
        XCTAssertEqual(decoded.appName, set.appName)
        XCTAssertEqual(decoded.pages.count, set.pages.count)
    }

    func testScreenshotPageEncodeDecodeRoundTrip() throws {
        var page = ScreenshotPage.makeDefault(index: 3)
        page.titleText = "Hello"
        page.subtitleText = "World"
        page.videoTrimStartSeconds = 1
        page.videoTrimEndSeconds = 3

        let data = try encoder.encode(page)
        let decoded = try decoder.decode(ScreenshotPage.self, from: data)

        XCTAssertEqual(decoded.name, page.name)
        XCTAssertEqual(decoded.titleText, "Hello")
        XCTAssertEqual(decoded.subtitleText, "World")
        XCTAssertEqual(decoded.videoTrimStartSeconds, 1)
        XCTAssertEqual(decoded.videoTrimEndSeconds, 3)
    }

    func testAppProfileEncodeDecodeRoundTrip() throws {
        let profile = AppProfile.makeDefault(index: 2)
        let data = try encoder.encode(profile)
        let decoded = try decoder.decode(AppProfile.self, from: data)

        XCTAssertEqual(decoded.appName, profile.appName)
        XCTAssertEqual(decoded.displayName, profile.displayName)
        XCTAssertEqual(decoded.defaultTargetPlatforms, profile.defaultTargetPlatforms)
    }

    func testExportProfileNamingSanity() {
        XCTAssertFalse(ExportProfile.all.isEmpty)
        XCTAssertTrue(ExportProfile.all.contains(where: { $0.id == "app-store-organized" }))
        XCTAssertTrue(ExportProfile.all.allSatisfy { !$0.id.isEmpty && !$0.displayName.isEmpty })
    }

    func testColorPresetAvailability() {
        XCTAssertFalse(ColorPreset.all.isEmpty)
        XCTAssertTrue(ColorPreset.all.contains(where: { $0.id == ColorPreset.defaultPreset.id }))
    }

    func testTextPresetAvailability() {
        XCTAssertFalse(TextPreset.all.isEmpty)
        XCTAssertTrue(TextPresetCategory.allCases.allSatisfy { category in
            TextPreset.all.contains(where: { $0.category == category })
        })
    }

    func testValidationEmptySetProducesError() {
        let service = ValidationService()
        let emptySet = ScreenshotSet(
            id: UUID(),
            name: "Empty",
            appName: "App",
            targetPlatformLabel: "iPhone",
            pages: [],
            selectedPageID: nil
        )

        let issues = service.validateSet(emptySet, selectedExportProfileID: "simple-numbered")
        XCTAssertTrue(issues.contains(where: { $0.severity == .error && $0.message.contains("nema nijednu stranicu") }))
    }

    func testValidationPageWithoutScreenshotProducesError() {
        let service = ValidationService()
        var page = ScreenshotPage.makeDefault(index: 1)
        page.screenshotPNGData = nil

        let issues = service.validatePage(page, setID: UUID())
        XCTAssertTrue(issues.contains(where: { $0.severity == .error && $0.message.contains("nema importovanu screenshot sliku") }))
    }

    func testValidationValidPagePassesBasicValidation() {
        let service = ValidationService()
        var page = ScreenshotPage.makeDefault(index: 1)
        page.screenshotPNGData = Data([0x89, 0x50, 0x4E, 0x47])
        page.titleText = "Title"
        page.subtitleText = "Subtitle"

        let issues = service.validatePage(page, setID: UUID())
        XCTAssertFalse(issues.contains(where: { $0.severity == .error }))
    }

    func testValidationMissingAppNameProducesError() {
        let service = ValidationService()
        let set = ScreenshotSet(
            id: UUID(),
            name: "Set",
            appName: "   ",
            targetPlatformLabel: "iPhone",
            pages: [ScreenshotPage.makeDefault(index: 1)],
            selectedPageID: nil
        )

        let issues = service.validateSet(set, selectedExportProfileID: "simple-numbered")
        XCTAssertTrue(issues.contains(where: { $0.severity == .error && $0.message.contains("nema app name") }))
    }

    func testExportNamingSanitizedFilenameIsNonEmpty() {
        let naming = ExportNamingService()
        XCTAssertEqual(naming.sanitizeName("///***"), "Item")
        XCTAssertFalse(naming.sanitizeName("Valid Name").isEmpty)
    }

    func testExportNamingDuplicateFilenamesGetSuffix() throws {
        let naming = ExportNamingService()
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("LaunchFrameTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let baseFileName = "01-Home.png"
        let first = tempDir.appendingPathComponent(baseFileName)
        try Data().write(to: first)

        let candidate = naming.makeNonOverwritingURL(fileName: baseFileName, in: tempDir)
        XCTAssertEqual(candidate.lastPathComponent, "01-Home-2.png")
    }

    func testExportNamingAppStoreOrganizedPathGeneratedCorrectly() {
        let naming = ExportNamingService()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("launchframe-tests", isDirectory: true)
        let profile = ExportProfile.all.first(where: { $0.id == "app-store-organized" }) ?? ExportProfile.defaultProfile
        let set = ScreenshotSet(
            id: UUID(),
            name: "Set 1",
            appName: "My Cool App",
            targetPlatformLabel: "iPhone 6.7",
            pages: [ScreenshotPage.makeDefault(index: 1)],
            selectedPageID: nil
        )

        let folderURL = naming.folderURL(for: set, rootFolderURL: root, profile: profile)
        XCTAssertEqual(folderURL.lastPathComponent, naming.sanitizeName(set.targetPlatformLabel))
        XCTAssertEqual(folderURL.deletingLastPathComponent().lastPathComponent, naming.sanitizeName(set.appName))
    }

    func testExportServiceRejectsInvalidDimensionsGracefully() {
        let service = ExportService()
        XCTAssertThrowsError(try service.validateCanvasSize(.zero)) { error in
            XCTAssertEqual(error as? ExportError, .invalidDeviceDimensions)
        }
    }

    func testExportServiceRejectsMissingScreenshotInScreenshotMode() {
        let service = ExportService()
        var page = ScreenshotPage.makeDefault(index: 1)
        page.contentMode = .screenshot

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("launchframe-export-\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: outputURL) }

        do {
            try service.exportPNG(page: page, image: nil, to: outputURL)
            XCTFail("Expected export to fail when screenshot image is missing")
        } catch {
            XCTAssertEqual(error as? ExportError, .missingScreenshotData)
        }
    }

    func testExportServiceExportsValidPNG() throws {
        let service = ExportService()
        var page = ScreenshotPage.makeDefault(index: 1)
        page.contentMode = .screenshot
        let image = NSImage(size: NSSize(width: 200, height: 400))

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("launchframe-export-\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: outputURL) }

        try service.exportPNG(page: page, image: image, to: outputURL)

        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: outputURL.path, isDirectory: &isDirectory))
        XCTAssertFalse(isDirectory.boolValue)
    }

    func testEnsureFileExtensionAppendsWhenMissing() {
        let input = URL(fileURLWithPath: "/tmp/project")
        let output = FileAccessHelper.ensureFileExtension(input, requiredExtension: "launchframe")
        XCTAssertEqual(output.pathExtension, "launchframe")
    }

    func testEnsureFileExtensionKeepsExistingExtension() {
        let input = URL(fileURLWithPath: "/tmp/project.launchframe")
        let output = FileAccessHelper.ensureFileExtension(input, requiredExtension: "launchframe")
        XCTAssertEqual(output.path, input.path)
    }

    func testVerifyWritableDirectoryByTempFileSucceedsForTemporaryDirectory() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent("LaunchFrameWriteProbe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }
        XCTAssertNoThrow(try FileAccessHelper.verifyWritableDirectoryByTempFile(tempDir))
    }
}
