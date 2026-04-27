import Foundation

final class ValidationService {
    private let exportNamingService: ExportNamingService

    init(exportNamingService: ExportNamingService = ExportNamingService()) {
        self.exportNamingService = exportNamingService
    }

    func validateProject(_ project: LaunchFrameProject, selectedExportProfileID: String?) -> [ScreenshotValidationIssue] {
        var issues: [ScreenshotValidationIssue] = []

        if selectedExportProfileID == nil || selectedExportProfileID?.isEmpty == true {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Export profile nije izabran.",
                    suggestedFix: "Izaberi Export Profile pre batch export-a."
                )
            )
        }

        for set in project.sets {
            issues.append(contentsOf: validateSet(set, selectedExportProfileID: selectedExportProfileID))
        }

        return issues
    }

    func validateSet(_ set: ScreenshotSet, selectedExportProfileID: String?) -> [ScreenshotValidationIssue] {
        var issues: [ScreenshotValidationIssue] = []

        if set.appName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Set nema app name.",
                    setID: set.id,
                    suggestedFix: "Popuni App Name u set podešavanjima."
                )
            )
        }

        if set.targetPlatformLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Set nema target platform label.",
                    setID: set.id,
                    suggestedFix: "Popuni Target Platform polje."
                )
            )
        }

        if set.pages.isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Set nema nijednu stranicu.",
                    setID: set.id,
                    suggestedFix: "Dodaj bar jednu screenshot stranicu."
                )
            )
        }

        let sanitizedApp = exportNamingService.sanitizeName(set.appName)
        let sanitizedPlatform = exportNamingService.sanitizeName(set.targetPlatformLabel)
        if sanitizedApp.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || sanitizedPlatform.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Nazivi foldera za export nisu validni posle sanitizacije.",
                    setID: set.id,
                    suggestedFix: "Koristi slova i brojeve u app/platform nazivima."
                )
            )
        }

        for page in set.pages {
            issues.append(contentsOf: validatePage(page, setID: set.id))

            let sanitizedPage = exportNamingService.sanitizeName(page.name)
            if sanitizedPage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                issues.append(
                    ScreenshotValidationIssue(
                        severity: .error,
                        message: "Naziv fajla za stranicu je nevalidan posle sanitizacije.",
                        setID: set.id,
                        pageID: page.id,
                        suggestedFix: "Promeni naziv stranice tako da sadrži slova/brojeve."
                    )
                )
            }
        }

        if selectedExportProfileID == nil || selectedExportProfileID?.isEmpty == true {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Export profile nije izabran.",
                    setID: set.id,
                    suggestedFix: "Izaberi Export Profile pre export-a seta."
                )
            )
        }

        return issues
    }

    func validatePage(_ page: ScreenshotPage, setID: UUID?) -> [ScreenshotValidationIssue] {
        var issues: [ScreenshotValidationIssue] = []

        if page.titleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .warning,
                    message: "Page title je prazan.",
                    setID: setID,
                    pageID: page.id,
                    suggestedFix: "Dodaj naslov za bolji App Store storytelling."
                )
            )
        }

        if page.subtitleText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .warning,
                    message: "Page subtitle je prazan.",
                    setID: setID,
                    pageID: page.id,
                    suggestedFix: "Dodaj subtitle kako bi poruka bila jasnija."
                )
            )
        }

        if page.screenshotPNGData == nil {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Page nema importovanu screenshot sliku.",
                    setID: setID,
                    pageID: page.id,
                    suggestedFix: "Importuj sliku pre export-a."
                )
            )
        }

        let size = page.devicePreset.size
        if !size.width.isFinite || !size.height.isFinite || size.width <= 0 || size.height <= 0 {
            issues.append(
                ScreenshotValidationIssue(
                    severity: .error,
                    message: "Device preset ima nevalidne dimenzije.",
                    setID: setID,
                    pageID: page.id,
                    suggestedFix: "Ponovo izaberi validan device preset."
                )
            )
        }

        return issues
    }
}
