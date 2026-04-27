import Foundation
import CoreGraphics

enum DevicePreset: String, Codable, CaseIterable, Identifiable {
    case iphone67Portrait
    case iphone65Portrait
    case iphone55Portrait
    case ipad129Portrait
    case ipad129Landscape
    case ipad11Portrait
    case ipad11Landscape

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .iphone67Portrait: return "iPhone 6.7\" Portrait"
        case .iphone65Portrait: return "iPhone 6.5\" Portrait"
        case .iphone55Portrait: return "iPhone 5.5\" Portrait"
        case .ipad129Portrait: return "iPad Pro 12.9\" Portrait"
        case .ipad129Landscape: return "iPad Pro 12.9\" Landscape"
        case .ipad11Portrait: return "iPad Pro 11\" Portrait"
        case .ipad11Landscape: return "iPad Pro 11\" Landscape"
        }
    }

    var size: CGSize {
        switch self {
        case .iphone67Portrait: return CGSize(width: 1290, height: 2796)
        case .iphone65Portrait: return CGSize(width: 1242, height: 2688)
        case .iphone55Portrait: return CGSize(width: 1242, height: 2208)
        case .ipad129Portrait: return CGSize(width: 2048, height: 2732)
        case .ipad129Landscape: return CGSize(width: 2732, height: 2048)
        case .ipad11Portrait: return CGSize(width: 1668, height: 2388)
        case .ipad11Landscape: return CGSize(width: 2388, height: 1668)
        }
    }

    var familyName: String {
        switch self {
        case .iphone67Portrait, .iphone65Portrait, .iphone55Portrait:
            return "iPhone"
        case .ipad129Portrait, .ipad129Landscape, .ipad11Portrait, .ipad11Landscape:
            return "iPad"
        }
    }

    var resolutionLabel: String {
        "\(Int(size.width)) × \(Int(size.height))"
    }

    var frameMatchModelID: String {
        switch self {
        case .iphone67Portrait:
            return "iphone17ProMax"
        case .iphone65Portrait:
            return "iphone17Pro"
        case .iphone55Portrait:
            return "iphone17"
        case .ipad129Portrait, .ipad129Landscape:
            return "ipadPro13"
        case .ipad11Portrait, .ipad11Landscape:
            return "ipadPro11"
        }
    }
}
