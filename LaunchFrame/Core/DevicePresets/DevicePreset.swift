import Foundation
import CoreGraphics

enum DevicePreset: String, Codable, CaseIterable, Identifiable {
    // App Store Connect screenshot display classes:
    // We model display classes (size buckets), not every physical device model.
    case iphone69Portrait1320x2868
    case iphone69Landscape2868x1320
    case iphone69Portrait = "iphone67Portrait"
    case iphone69Landscape
    case iphone69Portrait1260x2736
    case iphone69Landscape2736x1260
    case iphone65Portrait1284x2778
    case iphone65Landscape2778x1284
    case iphone65Portrait = "iphone65Portrait"
    case iphone65Landscape
    case iphone63Portrait
    case iphone63Landscape
    case iphone61Portrait
    case iphone61Landscape
    case iphone55Portrait
    case iphone55Landscape
    case ipad13Portrait
    case ipad13Landscape
    case ipad129Portrait
    case ipad129Landscape
    case ipad11Portrait
    case ipad11Landscape
    case mac2880x1800
    case mac2560x1600
    case mac1440x900
    case mac1280x800
    case appleTV1920x1080

    var id: String { rawValue }

    var displayClassName: String {
        switch self {
        case .iphone69Portrait1320x2868, .iphone69Landscape2868x1320,
                .iphone69Portrait, .iphone69Landscape,
                .iphone69Portrait1260x2736, .iphone69Landscape2736x1260:
            return "6.9\" Display"
        case .iphone65Portrait1284x2778, .iphone65Landscape2778x1284, .iphone65Portrait, .iphone65Landscape:
            return "6.5\" Display"
        case .iphone63Portrait, .iphone63Landscape:
            return "6.3\" Display"
        case .iphone61Portrait, .iphone61Landscape:
            return "6.1\" Display"
        case .iphone55Portrait, .iphone55Landscape:
            return "5.5\" Display"
        case .ipad13Portrait, .ipad13Landscape:
            return "13\" Display"
        case .ipad129Portrait, .ipad129Landscape:
            return "12.9\" Display"
        case .ipad11Portrait, .ipad11Landscape:
            return "11\" Display"
        case .mac2880x1800, .mac2560x1600, .mac1440x900, .mac1280x800:
            return "16:10 Display"
        case .appleTV1920x1080:
            return "Display"
        }
    }

    var displayName: String {
        switch self {
        case .mac2880x1800, .mac2560x1600, .mac1440x900, .mac1280x800:
            return "Mac · \(displayClassName) · \(resolutionLabel)"
        case .appleTV1920x1080:
            return "Apple TV · \(displayClassName) · \(resolutionLabel)"
        default:
            return "\(familyName) · \(displayClassName) · \(orientationTitle) · \(resolutionLabel)"
        }
    }

    var size: CGSize {
        switch self {
        case .iphone69Portrait1320x2868: return CGSize(width: 1320, height: 2868)
        case .iphone69Landscape2868x1320: return CGSize(width: 2868, height: 1320)
        case .iphone69Portrait: return CGSize(width: 1290, height: 2796)
        case .iphone69Landscape: return CGSize(width: 2796, height: 1290)
        case .iphone69Portrait1260x2736: return CGSize(width: 1260, height: 2736)
        case .iphone69Landscape2736x1260: return CGSize(width: 2736, height: 1260)
        case .iphone65Portrait1284x2778: return CGSize(width: 1284, height: 2778)
        case .iphone65Landscape2778x1284: return CGSize(width: 2778, height: 1284)
        case .iphone65Portrait: return CGSize(width: 1242, height: 2688)
        case .iphone65Landscape: return CGSize(width: 2688, height: 1242)
        case .iphone63Portrait: return CGSize(width: 1179, height: 2556)
        case .iphone63Landscape: return CGSize(width: 2556, height: 1179)
        case .iphone61Portrait: return CGSize(width: 1170, height: 2532)
        case .iphone61Landscape: return CGSize(width: 2532, height: 1170)
        case .iphone55Portrait: return CGSize(width: 1242, height: 2208)
        case .iphone55Landscape: return CGSize(width: 2208, height: 1242)
        case .ipad13Portrait: return CGSize(width: 2064, height: 2752)
        case .ipad13Landscape: return CGSize(width: 2752, height: 2064)
        case .ipad129Portrait: return CGSize(width: 2048, height: 2732)
        case .ipad129Landscape: return CGSize(width: 2732, height: 2048)
        case .mac2880x1800: return CGSize(width: 2880, height: 1800)
        case .mac2560x1600: return CGSize(width: 2560, height: 1600)
        case .mac1440x900: return CGSize(width: 1440, height: 900)
        case .mac1280x800: return CGSize(width: 1280, height: 800)
        case .ipad11Portrait: return CGSize(width: 1668, height: 2388)
        case .ipad11Landscape: return CGSize(width: 2388, height: 1668)
        case .appleTV1920x1080: return CGSize(width: 1920, height: 1080)
        }
    }

    var familyName: String {
        switch self {
        case .iphone69Portrait1320x2868, .iphone69Landscape2868x1320,
                .iphone69Portrait, .iphone69Landscape,
                .iphone69Portrait1260x2736, .iphone69Landscape2736x1260,
                .iphone65Portrait1284x2778, .iphone65Landscape2778x1284,
                .iphone65Portrait, .iphone65Landscape,
                .iphone63Portrait, .iphone63Landscape,
                .iphone61Portrait, .iphone61Landscape,
                .iphone55Portrait, .iphone55Landscape:
            return "iPhone"
        case .ipad13Portrait, .ipad13Landscape,
                .ipad129Portrait, .ipad129Landscape,
                .ipad11Portrait, .ipad11Landscape:
            return "iPad"
        case .mac2880x1800, .mac2560x1600, .mac1440x900, .mac1280x800:
            return "Mac"
        case .appleTV1920x1080:
            return "Apple TV"
        }
    }

    var resolutionLabel: String {
        "\(Int(size.width)) × \(Int(size.height))"
    }

    var orientationTitle: String {
        size.width > size.height ? "Landscape" : "Portrait"
    }

    var associatedDeviceHints: [String] {
        switch self {
        case .iphone69Portrait1320x2868, .iphone69Landscape2868x1320,
                .iphone69Portrait, .iphone69Landscape,
                .iphone69Portrait1260x2736, .iphone69Landscape2736x1260:
            return ["iPhone Air", "iPhone 17 Pro Max", "iPhone 16 Pro Max", "iPhone 16 Plus", "iPhone 15 Pro Max", "iPhone 15 Plus", "iPhone 14 Pro Max"]
        case .iphone65Portrait1284x2778, .iphone65Landscape2778x1284,
                .iphone65Portrait, .iphone65Landscape:
            return ["iPhone 14 Plus", "iPhone 13 Pro Max", "iPhone 12 Pro Max", "iPhone 11 Pro Max", "iPhone 11", "iPhone XS Max", "iPhone XR"]
        case .ipad13Portrait, .ipad13Landscape:
            return ["iPad Pro 13\""]
        case .ipad129Portrait, .ipad129Landscape:
            return ["iPad Pro 12.9\""]
        default:
            return []
        }
    }

    var exportFolderName: String {
        let classSlug = displayClassName
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: ".", with: "_")
            .replacingOccurrences(of: ":", with: "_")
            .replacingOccurrences(of: " ", with: "_")
        let familySlug = familyName.replacingOccurrences(of: " ", with: "_")
        let orientationSlug = orientationTitle.replacingOccurrences(of: " ", with: "_")
        return "\(familySlug)_\(classSlug)_\(orientationSlug)_\(Int(size.width))x\(Int(size.height))"
    }

    var frameMatchModelID: String {
        switch self {
        case .iphone69Portrait1320x2868, .iphone69Landscape2868x1320,
                .iphone69Portrait, .iphone69Landscape,
                .iphone69Portrait1260x2736, .iphone69Landscape2736x1260:
            return "iphone17ProMax"
        case .iphone65Portrait1284x2778, .iphone65Landscape2778x1284, .iphone65Portrait, .iphone65Landscape:
            return "iphone17Pro"
        case .iphone63Portrait, .iphone63Landscape, .iphone61Portrait, .iphone61Landscape, .iphone55Portrait, .iphone55Landscape:
            return "iphone17"
        case .ipad13Portrait, .ipad13Landscape:
            return "ipadPro13"
        case .ipad129Portrait, .ipad129Landscape:
            return "ipadPro13"
        case .ipad11Portrait, .ipad11Landscape:
            return "ipadPro11"
        case .mac2880x1800, .mac2560x1600, .mac1440x900, .mac1280x800, .appleTV1920x1080:
            return "none"
        }
    }
}
