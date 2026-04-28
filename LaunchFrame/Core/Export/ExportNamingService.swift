import Foundation

final class ExportNamingService {
    func folderURL(for set: ScreenshotSet, rootFolderURL: URL, profile: ExportProfile) -> URL {
        switch profile.folderNamingMode {
        case .flat:
            if profile.includeSetName {
                return rootFolderURL.appendingPathComponent(sanitizeName(set.name), isDirectory: true)
            }
            return rootFolderURL
        case .setName:
            return rootFolderURL.appendingPathComponent(sanitizeName(set.name), isDirectory: true)
        case .appThenPlatform:
            let appFolder = sanitizeName(set.appName)
            let platformFolder = sanitizeName(set.targetPlatformLabel)
            return rootFolderURL
                .appendingPathComponent(appFolder, isDirectory: true)
                .appendingPathComponent(platformFolder, isDirectory: true)
        }
    }

    func presetFolderURL(for page: ScreenshotPage, parentFolderURL: URL) -> URL {
        parentFolderURL.appendingPathComponent(page.devicePreset.exportFolderName, isDirectory: true)
    }

    func fileName(for page: ScreenshotPage, index: Int, profile: ExportProfile) -> String {
        let pageIndex = String(format: "%02d", index + 1)
        let pageName = sanitizeName(page.name)
        let presetName = sanitizeName(page.devicePreset.displayName)
        let templateName = sanitizeName(TemplateStyle.displayName(forID: page.selectedTemplateName))

        var parts: [String] = []
        if profile.includePageIndex {
            parts.append(pageIndex)
        }

        switch profile.fileNamingMode {
        case .numberedTitle:
            if profile.includeDevicePreset {
                parts.append(presetName)
            }
            parts.append(pageName)
        case .numberedDeviceTitle:
            parts.append(presetName)
            parts.append(pageName)
        case .numberedTemplateTitle:
            parts.append(templateName)
            parts.append(pageName)
        }

        return "\(parts.joined(separator: "-")).\(profile.imageFormat.rawValue)"
    }

    func makeNonOverwritingURL(fileName: String, in folderURL: URL) -> URL {
        let baseURL = folderURL.appendingPathComponent(fileName)
        if !FileManager.default.fileExists(atPath: baseURL.path) {
            return baseURL
        }

        let ext = baseURL.pathExtension
        let stem = baseURL.deletingPathExtension().lastPathComponent
        var counter = 2
        while true {
            let candidate = folderURL.appendingPathComponent("\(stem)-\(counter).\(ext)")
            if !FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
            counter += 1
        }
    }

    func sanitizeName(_ input: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_ "))
        let filteredScalars = input.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
        let filtered = String(filteredScalars)
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "--+", with: "-", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))

        return filtered.isEmpty ? "Item" : filtered
    }
}
