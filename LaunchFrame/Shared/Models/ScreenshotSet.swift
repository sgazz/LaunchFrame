import Foundation

struct ScreenshotSet: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var appName: String
    var targetPlatformLabel: String
    var pages: [ScreenshotPage]
    var selectedPageID: UUID?

    static func makeDefault(index: Int) -> ScreenshotSet {
        let page = ScreenshotPage.makeDefault(index: 1)
        return ScreenshotSet(
            id: UUID(),
            name: "Set \(index)",
            appName: "New App",
            targetPlatformLabel: "iPhone",
            pages: [page],
            selectedPageID: page.id
        )
    }
}
