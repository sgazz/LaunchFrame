import Foundation

struct LaunchFrameProject: Codable {
    var sets: [ScreenshotSet]
    var selectedSetID: UUID?
    var appProfiles: [AppProfile]
    var selectedAppProfileID: UUID?

    static let `default` = LaunchFrameProject(
        sets: [ScreenshotSet.makeDefault(index: 1)],
        selectedSetID: nil,
        appProfiles: AppProfile.defaults,
        selectedAppProfileID: AppProfile.defaults.first?.id
    )

    enum CodingKeys: String, CodingKey {
        case sets
        case selectedSetID
        case appProfiles
        case selectedAppProfileID
    }

    init(
        sets: [ScreenshotSet],
        selectedSetID: UUID?,
        appProfiles: [AppProfile] = AppProfile.defaults,
        selectedAppProfileID: UUID? = AppProfile.defaults.first?.id
    ) {
        self.sets = sets
        self.selectedSetID = selectedSetID
        self.appProfiles = appProfiles
        self.selectedAppProfileID = selectedAppProfileID
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sets = try container.decodeIfPresent([ScreenshotSet].self, forKey: .sets) ?? [ScreenshotSet.makeDefault(index: 1)]
        selectedSetID = try container.decodeIfPresent(UUID.self, forKey: .selectedSetID)
        appProfiles = try container.decodeIfPresent([AppProfile].self, forKey: .appProfiles) ?? AppProfile.defaults
        selectedAppProfileID = try container.decodeIfPresent(UUID.self, forKey: .selectedAppProfileID) ?? appProfiles.first?.id
    }
}
