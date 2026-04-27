import Foundation

struct AppProfile: Identifiable, Codable, Hashable {
    var id: UUID
    var appName: String
    var displayName: String
    var defaultColorPresetID: String?
    var defaultTemplateID: String?
    var defaultExportProfileID: String?
    var defaultTextPresetCategory: TextPresetCategory?
    var defaultTargetPlatforms: [String]
    var exportFolderHint: String?
    var notes: String?

    static let defaults: [AppProfile] = [
        AppProfile(
            id: UUID(),
            appName: "Infinity Paper",
            displayName: "Infinity Paper",
            defaultColorPresetID: "soft-paper",
            defaultTemplateID: "paper-calm",
            defaultExportProfileID: "app-store-organized",
            defaultTextPresetCategory: .hero,
            defaultTargetPlatforms: ["iPhone", "iPad"],
            exportFolderHint: "Infinity-Paper",
            notes: "Primary visual style for clean, calm app story."
        ),
        AppProfile(
            id: UUID(),
            appName: "Medicorder",
            displayName: "Medicorder",
            defaultColorPresetID: "medical-tech",
            defaultTemplateID: "medical-tech",
            defaultExportProfileID: "app-store-organized",
            defaultTextPresetCategory: .feature,
            defaultTargetPlatforms: ["iPhone"],
            exportFolderHint: "Medicorder",
            notes: "Healthcare-focused feature screenshots."
        ),
        AppProfile(
            id: UUID(),
            appName: "Neowise",
            displayName: "Neowise",
            defaultColorPresetID: "purple-premium",
            defaultTemplateID: "purple-glow",
            defaultExportProfileID: "app-store-organized",
            defaultTextPresetCategory: .productivity,
            defaultTargetPlatforms: ["iPhone", "iPad"],
            exportFolderHint: "Neowise",
            notes: "Premium and modern gradient-first visuals."
        ),
        AppProfile(
            id: UUID(),
            appName: "Manualfor.life",
            displayName: "Manualfor.life",
            defaultColorPresetID: "soft-paper",
            defaultTemplateID: "minimal-light",
            defaultExportProfileID: "app-store-organized",
            defaultTextPresetCategory: .simplicity,
            defaultTargetPlatforms: ["iPhone"],
            exportFolderHint: "Manualfor-life",
            notes: "Minimal, editorial narrative style."
        ),
        AppProfile(
            id: UUID(),
            appName: "Squart",
            displayName: "Squart",
            defaultColorPresetID: "game-neon",
            defaultTemplateID: "game-neon",
            defaultExportProfileID: "device-preset-included",
            defaultTextPresetCategory: .creativity,
            defaultTargetPlatforms: ["iPhone", "iPad"],
            exportFolderHint: "Squart",
            notes: "Bold game-style visual identity."
        )
    ]

    static func makeDefault(index: Int) -> AppProfile {
        AppProfile(
            id: UUID(),
            appName: "New App \(index)",
            displayName: "Profile \(index)",
            defaultColorPresetID: nil,
            defaultTemplateID: nil,
            defaultExportProfileID: nil,
            defaultTextPresetCategory: nil,
            defaultTargetPlatforms: ["iPhone"],
            exportFolderHint: nil,
            notes: nil
        )
    }
}
