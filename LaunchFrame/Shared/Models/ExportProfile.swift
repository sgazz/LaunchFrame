import Foundation

enum ExportFolderNamingMode: String, Codable, CaseIterable {
    case flat
    case appThenPlatform
    case setName
}

enum ExportFileNamingMode: String, Codable, CaseIterable {
    case numberedTitle
    case numberedDeviceTitle
    case numberedTemplateTitle
}

enum ExportImageFormat: String, Codable, CaseIterable {
    case png
}

struct ExportProfile: Identifiable, Hashable {
    let id: String
    let displayName: String
    let folderNamingMode: ExportFolderNamingMode
    let fileNamingMode: ExportFileNamingMode
    let includeSetName: Bool
    let includeDevicePreset: Bool
    let includePageIndex: Bool
    let imageFormat: ExportImageFormat

    static let all: [ExportProfile] = [
        ExportProfile(
            id: "simple-numbered",
            displayName: "Simple Numbered",
            folderNamingMode: .flat,
            fileNamingMode: .numberedTitle,
            includeSetName: false,
            includeDevicePreset: false,
            includePageIndex: true,
            imageFormat: .png
        ),
        ExportProfile(
            id: "app-store-organized",
            displayName: "App Store Organized",
            folderNamingMode: .appThenPlatform,
            fileNamingMode: .numberedTitle,
            includeSetName: false,
            includeDevicePreset: false,
            includePageIndex: true,
            imageFormat: .png
        ),
        ExportProfile(
            id: "device-preset-included",
            displayName: "Device Preset Included",
            folderNamingMode: .flat,
            fileNamingMode: .numberedDeviceTitle,
            includeSetName: false,
            includeDevicePreset: true,
            includePageIndex: true,
            imageFormat: .png
        ),
        ExportProfile(
            id: "template-included",
            displayName: "Template Included",
            folderNamingMode: .flat,
            fileNamingMode: .numberedTemplateTitle,
            includeSetName: false,
            includeDevicePreset: false,
            includePageIndex: true,
            imageFormat: .png
        )
    ]

    static let defaultProfile = all[0]
}
