import AppKit

struct ImportedImage {
    let image: NSImage
    let pngData: Data
}

final class ImageImportService {
    func importImage(from url: URL) throws -> ImportedImage {
        let image = NSImage(contentsOf: url)
        guard let image else {
            throw ImageImportError.unreadableFile
        }

        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            throw ImageImportError.unsupportedFormat
        }

        return ImportedImage(image: image, pngData: pngData)
    }

    func imageFromPNGData(_ data: Data) -> NSImage? {
        NSImage(data: data)
    }
}

enum ImageImportError: Error, LocalizedError {
    case unreadableFile
    case unsupportedFormat

    var errorDescription: String? {
        switch self {
        case .unreadableFile:
            return "Nije moguće učitati sliku sa izabrane putanje."
        case .unsupportedFormat:
            return "Format slike nije podržan za import."
        }
    }
}
