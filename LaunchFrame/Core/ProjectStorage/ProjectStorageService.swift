import Foundation

final class ProjectStorageService {
    func save(project: LaunchFrameProject, to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(project)
        try data.write(to: url, options: .atomic)
    }

    func loadProject(from url: URL) throws -> LaunchFrameProject {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode(LaunchFrameProject.self, from: data)
    }
}
