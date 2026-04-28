import SwiftUI
import AppKit

enum DeviceFrameFamily: String, Codable, CaseIterable {
    case iPhone
    case iPad
    case generic
}

struct DeviceFrameStyle: Identifiable, Hashable {
    let id: String
    let displayName: String
    let deviceFamily: DeviceFrameFamily
    let assetName: String?
    let isOfficialAppleAsset: Bool
    let defaultScale: Double
    let defaultCornerRadius: Double

    static let none = DeviceFrameStyle(
        id: "none",
        displayName: "None",
        deviceFamily: .generic,
        assetName: nil,
        isOfficialAppleAsset: false,
        defaultScale: 1.0,
        defaultCornerRadius: 28
    )

    static let all: [DeviceFrameStyle] = [
        .none,
        DeviceFrameStyle(
            id: "generic-iphone-dark",
            displayName: "Generic iPhone Dark",
            deviceFamily: .iPhone,
            assetName: nil,
            isOfficialAppleAsset: false,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "generic-iphone-light",
            displayName: "Generic iPhone Light",
            deviceFamily: .iPhone,
            assetName: nil,
            isOfficialAppleAsset: false,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "generic-ipad-dark",
            displayName: "Generic iPad Dark",
            deviceFamily: .iPad,
            assetName: nil,
            isOfficialAppleAsset: false,
            defaultScale: 1.0,
            defaultCornerRadius: 24
        ),
        DeviceFrameStyle(
            id: "generic-ipad-light",
            displayName: "Generic iPad Light",
            deviceFamily: .iPad,
            assetName: nil,
            isOfficialAppleAsset: false,
            defaultScale: 1.0,
            defaultCornerRadius: 24
        ),
        DeviceFrameStyle(
            id: "official-iphone17",
            displayName: "Official iPhone 17 Placeholder",
            deviceFamily: .iPhone,
            assetName: "OfficialIPhone17Bezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "official-iphone17pro",
            displayName: "Official iPhone 17 Pro Placeholder",
            deviceFamily: .iPhone,
            assetName: "OfficialIPhone17ProBezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "official-iphone17promax",
            displayName: "Official iPhone 17 Pro Max Placeholder",
            deviceFamily: .iPhone,
            assetName: "OfficialIPhone17ProMaxBezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "official-iphone17air",
            displayName: "Official iPhone 17 Air Placeholder",
            deviceFamily: .iPhone,
            assetName: "OfficialIPhone17AirBezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 34
        ),
        DeviceFrameStyle(
            id: "official-ipadpro11",
            displayName: "Official iPad Pro 11 Placeholder",
            deviceFamily: .iPad,
            assetName: "OfficialIPadPro11Bezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 24
        ),
        DeviceFrameStyle(
            id: "official-ipadpro13",
            displayName: "Official iPad Pro 13 Placeholder",
            deviceFamily: .iPad,
            assetName: "OfficialIPadPro13Bezel",
            isOfficialAppleAsset: true,
            defaultScale: 1.0,
            defaultCornerRadius: 24
        )
    ]

    static func style(for id: String?) -> DeviceFrameStyle {
        guard let id else { return .none }
        return all.first(where: { $0.id == id }) ?? .none
    }

    var isNone: Bool {
        id == DeviceFrameStyle.none.id
    }

    var isGeneric: Bool {
        !isOfficialAppleAsset && !isNone
    }

    func hasAvailableOfficialAsset() -> Bool {
        guard let assetName else { return false }
        return NSImage(named: assetName) != nil
    }

    static func autoMatchedOfficialStyle(for preset: DevicePreset) -> DeviceFrameStyle? {
        switch preset.frameMatchModelID {
        case "iphone17":
            return style(for: "official-iphone17")
        case "iphone17Pro":
            return style(for: "official-iphone17pro")
        case "iphone17ProMax":
            return style(for: "official-iphone17promax")
        case "iphone17Air":
            return style(for: "official-iphone17air")
        case "ipadPro11":
            return style(for: "official-ipadpro11")
        case "ipadPro13":
            return style(for: "official-ipadpro13")
        default:
            return nil
        }
    }

    static func bestGenericStyle(for preset: DevicePreset) -> DeviceFrameStyle {
        if preset.familyName == "iPad" {
            return style(for: "generic-ipad-dark")
        }
        if preset.familyName == "iPhone" {
            return style(for: "generic-iphone-dark")
        }
        return .none
    }
}
