import Foundation

enum ValidationSeverity: String, Codable, CaseIterable {
    case info
    case warning
    case error
}

struct ScreenshotValidationIssue: Identifiable, Hashable {
    let id: UUID
    let severity: ValidationSeverity
    let message: String
    let setID: UUID?
    let pageID: UUID?
    let suggestedFix: String?

    init(
        id: UUID = UUID(),
        severity: ValidationSeverity,
        message: String,
        setID: UUID? = nil,
        pageID: UUID? = nil,
        suggestedFix: String? = nil
    ) {
        self.id = id
        self.severity = severity
        self.message = message
        self.setID = setID
        self.pageID = pageID
        self.suggestedFix = suggestedFix
    }
}
