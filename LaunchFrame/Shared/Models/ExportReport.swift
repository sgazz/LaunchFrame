import Foundation

enum ExportReportType: String, Codable {
    case selectedPage
    case selectedSet
    case allSets
    case video

    var displayName: String {
        switch self {
        case .selectedPage: return "Selected Page"
        case .selectedSet: return "Selected Set"
        case .allSets: return "All Sets"
        case .video: return "Video"
        }
    }
}

enum ExportedFileType: String, Codable {
    case png
    case mov
}

struct ExportedFileInfo: Identifiable, Codable, Hashable {
    var id: UUID
    var fileName: String
    var filePath: String
    var setName: String?
    var pageName: String?
    var devicePresetName: String
    var width: Int
    var height: Int
    var language: String?
    var fileType: ExportedFileType

    init(
        id: UUID = UUID(),
        fileName: String,
        filePath: String,
        setName: String? = nil,
        pageName: String? = nil,
        devicePresetName: String,
        width: Int,
        height: Int,
        language: String? = nil,
        fileType: ExportedFileType
    ) {
        self.id = id
        self.fileName = fileName
        self.filePath = filePath
        self.setName = setName
        self.pageName = pageName
        self.devicePresetName = devicePresetName
        self.width = width
        self.height = height
        self.language = language
        self.fileType = fileType
    }
}

struct ExportReport: Identifiable, Codable, Hashable {
    var id: UUID
    var exportDate: Date
    var exportType: ExportReportType
    var outputFolderPath: String
    var exportedFiles: [ExportedFileInfo]
    var warnings: [String]
    var errors: [String]

    init(
        id: UUID = UUID(),
        exportDate: Date = Date(),
        exportType: ExportReportType,
        outputFolderPath: String,
        exportedFiles: [ExportedFileInfo],
        warnings: [String] = [],
        errors: [String] = []
    ) {
        self.id = id
        self.exportDate = exportDate
        self.exportType = exportType
        self.outputFolderPath = outputFolderPath
        self.exportedFiles = exportedFiles
        self.warnings = warnings
        self.errors = errors
    }
}
