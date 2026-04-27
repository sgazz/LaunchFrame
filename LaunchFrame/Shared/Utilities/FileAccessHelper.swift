import Foundation

enum FileAccessError: Error, LocalizedError, Equatable {
    case invalidDirectory
    case directoryNotWritable

    var errorDescription: String? {
        switch self {
        case .invalidDirectory:
            return "Selected folder is invalid."
        case .directoryNotWritable:
            return "Selected folder is not writable."
        }
    }
}

enum FileAccessHelper {
    static func withSecurityScopedAccess<T>(_ url: URL, operation: () throws -> T) rethrows -> T {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        return try operation()
    }

    static func withSecurityScopedAccess<T>(_ url: URL, operation: () async throws -> T) async rethrows -> T {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing {
                url.stopAccessingSecurityScopedResource()
            }
        }
        return try await operation()
    }

    static func ensureFileExtension(_ url: URL, requiredExtension: String) -> URL {
        let normalizedExt = requiredExtension.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedExt.isEmpty else { return url }
        if url.pathExtension.lowercased() == normalizedExt {
            return url
        }
        return url.appendingPathExtension(normalizedExt)
    }

    static func verifyWritableDirectoryByTempFile(_ directoryURL: URL) throws {
        guard directoryURL.isFileURL else {
            throw FileAccessError.invalidDirectory
        }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directoryURL.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw FileAccessError.invalidDirectory
        }

        let probeURL = directoryURL.appendingPathComponent(".launchframe-write-test-\(UUID().uuidString)")
        do {
            try Data([0x00]).write(to: probeURL, options: .atomic)
            try? FileManager.default.removeItem(at: probeURL)
        } catch {
            throw FileAccessError.directoryNotWritable
        }
    }
}
