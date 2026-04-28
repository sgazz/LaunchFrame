import Foundation
import SwiftUI

enum GradientDirection: String, Codable, CaseIterable, Identifiable {
    case topToBottom
    case bottomToTop
    case leftToRight
    case rightToLeft
    case topLeftToBottomRight
    case topRightToBottomLeft
    case bottomLeftToTopRight
    case bottomRightToTopLeft

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .topToBottom: return "Top -> Bottom"
        case .bottomToTop: return "Bottom -> Top"
        case .leftToRight: return "Left -> Right"
        case .rightToLeft: return "Right -> Left"
        case .topLeftToBottomRight: return "Top Left -> Bottom Right"
        case .topRightToBottomLeft: return "Top Right -> Bottom Left"
        case .bottomLeftToTopRight: return "Bottom Left -> Top Right"
        case .bottomRightToTopLeft: return "Bottom Right -> Top Left"
        }
    }

    var swiftUIStartPoint: UnitPoint {
        switch self {
        case .topToBottom: return .top
        case .bottomToTop: return .bottom
        case .leftToRight: return .leading
        case .rightToLeft: return .trailing
        case .topLeftToBottomRight: return .topLeading
        case .topRightToBottomLeft: return .topTrailing
        case .bottomLeftToTopRight: return .bottomLeading
        case .bottomRightToTopLeft: return .bottomTrailing
        }
    }

    var swiftUIEndPoint: UnitPoint {
        switch self {
        case .topToBottom: return .bottom
        case .bottomToTop: return .top
        case .leftToRight: return .trailing
        case .rightToLeft: return .leading
        case .topLeftToBottomRight: return .bottomTrailing
        case .topRightToBottomLeft: return .bottomLeading
        case .bottomLeftToTopRight: return .topTrailing
        case .bottomRightToTopLeft: return .topLeading
        }
    }

    // CoreAnimation gradient points use top as y = 1 for consistency with current renderer.
    var coreAnimationStartPoint: CGPoint {
        switch self {
        case .topToBottom: return CGPoint(x: 0.5, y: 1.0)
        case .bottomToTop: return CGPoint(x: 0.5, y: 0.0)
        case .leftToRight: return CGPoint(x: 0.0, y: 0.5)
        case .rightToLeft: return CGPoint(x: 1.0, y: 0.5)
        case .topLeftToBottomRight: return CGPoint(x: 0.0, y: 1.0)
        case .topRightToBottomLeft: return CGPoint(x: 1.0, y: 1.0)
        case .bottomLeftToTopRight: return CGPoint(x: 0.0, y: 0.0)
        case .bottomRightToTopLeft: return CGPoint(x: 1.0, y: 0.0)
        }
    }

    var coreAnimationEndPoint: CGPoint {
        switch self {
        case .topToBottom: return CGPoint(x: 0.5, y: 0.0)
        case .bottomToTop: return CGPoint(x: 0.5, y: 1.0)
        case .leftToRight: return CGPoint(x: 1.0, y: 0.5)
        case .rightToLeft: return CGPoint(x: 0.0, y: 0.5)
        case .topLeftToBottomRight: return CGPoint(x: 1.0, y: 0.0)
        case .topRightToBottomLeft: return CGPoint(x: 0.0, y: 0.0)
        case .bottomLeftToTopRight: return CGPoint(x: 1.0, y: 1.0)
        case .bottomRightToTopLeft: return CGPoint(x: 0.0, y: 1.0)
        }
    }
}

enum PageContentMode: String, Codable, CaseIterable, Identifiable {
    case screenshot
    case video

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .screenshot: return "Screenshot Mode"
        case .video: return "Video Mode"
        }
    }
}

struct ScreenshotPage: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var devicePreset: DevicePreset
    var titleText: String
    var subtitleText: String
    var backgroundColor: CodableColor
    var gradientSecondColor: CodableColor?
    var useGradientBackground: Bool
    var gradientDirection: GradientDirection
    var screenshotPNGData: Data?
    var imageScale: Double
    var imageOffsetX: Double
    var imageOffsetY: Double
    var frameEnabled: Bool
    var frameStyleID: String?
    var autoMatchFrameEnabled: Bool
    var manualFrameStyleID: String?
    var frameScale: Double
    var frameShadowEnabled: Bool
    var frameCornerRadius: Double
    var titleFontName: String
    var subtitleFontName: String
    var titleFontSize: Double
    var subtitleFontSize: Double
    var titleColor: CodableColor
    var subtitleColor: CodableColor
    var titleWeight: TemplateFontWeight
    var subtitleWeight: TemplateFontWeight
    var titleYOffset: Double
    var subtitleYOffset: Double
    var selectedTemplateName: String?
    var selectedColorPresetID: String?
    var selectedTextPresetID: String?
    var contentMode: PageContentMode
    var videoFilePath: String?
    var videoTrimStartSeconds: Double
    var videoTrimEndSeconds: Double?
    var videoMuteAudio: Bool
    var localizedCopies: [LocalizedCopy]
    var activeLanguage: LocalizationLanguage

    init(
        id: UUID,
        name: String,
        devicePreset: DevicePreset,
        titleText: String,
        subtitleText: String,
        backgroundColor: CodableColor,
        gradientSecondColor: CodableColor?,
        useGradientBackground: Bool,
        gradientDirection: GradientDirection,
        screenshotPNGData: Data?,
        imageScale: Double,
        imageOffsetX: Double,
        imageOffsetY: Double,
        frameEnabled: Bool,
        frameStyleID: String?,
        autoMatchFrameEnabled: Bool,
        manualFrameStyleID: String?,
        frameScale: Double,
        frameShadowEnabled: Bool,
        frameCornerRadius: Double,
        titleFontName: String,
        subtitleFontName: String,
        titleFontSize: Double,
        subtitleFontSize: Double,
        titleColor: CodableColor,
        subtitleColor: CodableColor,
        titleWeight: TemplateFontWeight,
        subtitleWeight: TemplateFontWeight,
        titleYOffset: Double,
        subtitleYOffset: Double,
        selectedTemplateName: String?,
        selectedColorPresetID: String?,
        selectedTextPresetID: String?,
        contentMode: PageContentMode,
        videoFilePath: String?,
        videoTrimStartSeconds: Double,
        videoTrimEndSeconds: Double?,
        videoMuteAudio: Bool,
        localizedCopies: [LocalizedCopy],
        activeLanguage: LocalizationLanguage
    ) {
        self.id = id
        self.name = name
        self.devicePreset = devicePreset
        self.titleText = titleText
        self.subtitleText = subtitleText
        self.backgroundColor = backgroundColor
        self.gradientSecondColor = gradientSecondColor
        self.useGradientBackground = useGradientBackground
        self.gradientDirection = gradientDirection
        self.screenshotPNGData = screenshotPNGData
        self.imageScale = imageScale
        self.imageOffsetX = imageOffsetX
        self.imageOffsetY = imageOffsetY
        self.frameEnabled = frameEnabled
        self.frameStyleID = frameStyleID
        self.autoMatchFrameEnabled = autoMatchFrameEnabled
        self.manualFrameStyleID = manualFrameStyleID
        self.frameScale = frameScale
        self.frameShadowEnabled = frameShadowEnabled
        self.frameCornerRadius = frameCornerRadius
        self.titleFontName = titleFontName
        self.subtitleFontName = subtitleFontName
        self.titleFontSize = titleFontSize
        self.subtitleFontSize = subtitleFontSize
        self.titleColor = titleColor
        self.subtitleColor = subtitleColor
        self.titleWeight = titleWeight
        self.subtitleWeight = subtitleWeight
        self.titleYOffset = titleYOffset
        self.subtitleYOffset = subtitleYOffset
        self.selectedTemplateName = selectedTemplateName
        self.selectedColorPresetID = selectedColorPresetID
        self.selectedTextPresetID = selectedTextPresetID
        self.contentMode = contentMode
        self.videoFilePath = videoFilePath
        self.videoTrimStartSeconds = videoTrimStartSeconds
        self.videoTrimEndSeconds = videoTrimEndSeconds
        self.videoMuteAudio = videoMuteAudio
        self.localizedCopies = localizedCopies
        self.activeLanguage = activeLanguage
    }

    static func makeDefault(index: Int) -> ScreenshotPage {
        ScreenshotPage(
            id: UUID(),
            name: "Screen \(index)",
            devicePreset: .iphone69Portrait,
            titleText: UIConstants.defaultTitle,
            subtitleText: UIConstants.defaultSubtitle,
            backgroundColor: CodableColor(color: .blue),
            gradientSecondColor: nil,
            useGradientBackground: false,
            gradientDirection: .topLeftToBottomRight,
            screenshotPNGData: nil,
            imageScale: 1,
            imageOffsetX: 0,
            imageOffsetY: 0,
            frameEnabled: false,
            frameStyleID: DeviceFrameStyle.none.id,
            autoMatchFrameEnabled: true,
            manualFrameStyleID: nil,
            frameScale: DeviceFrameStyle.none.defaultScale,
            frameShadowEnabled: true,
            frameCornerRadius: DeviceFrameStyle.none.defaultCornerRadius,
            titleFontName: "System",
            subtitleFontName: "System",
            titleFontSize: TemplateStyle.defaultStyle.titleFontSize,
            subtitleFontSize: TemplateStyle.defaultStyle.subtitleFontSize,
            titleColor: CodableColor(color: TemplateStyle.defaultStyle.titleColor),
            subtitleColor: CodableColor(color: TemplateStyle.defaultStyle.subtitleColor),
            titleWeight: TemplateStyle.defaultStyle.titleWeight,
            subtitleWeight: TemplateStyle.defaultStyle.subtitleWeight,
            titleYOffset: TemplateStyle.defaultStyle.titleYOffset,
            subtitleYOffset: TemplateStyle.defaultStyle.subtitleYOffset,
            selectedTemplateName: TemplateStyle.defaultStyle.id,
            selectedColorPresetID: nil,
            selectedTextPresetID: nil,
            contentMode: .screenshot,
            videoFilePath: nil,
            videoTrimStartSeconds: 0,
            videoTrimEndSeconds: nil,
            videoMuteAudio: false,
            localizedCopies: [],
            activeLanguage: .english
        )
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case devicePreset
        case titleText
        case subtitleText
        case backgroundColor
        case gradientSecondColor
        case useGradientBackground
        case gradientDirection
        case screenshotPNGData
        case imageScale
        case imageOffsetX
        case imageOffsetY
        case frameEnabled
        case frameStyleID
        case autoMatchFrameEnabled
        case manualFrameStyleID
        case frameScale
        case frameShadowEnabled
        case frameCornerRadius
        case titleFontName
        case subtitleFontName
        case titleFontSize
        case subtitleFontSize
        case titleColor
        case subtitleColor
        case titleWeight
        case subtitleWeight
        case titleYOffset
        case subtitleYOffset
        case selectedTemplateName
        case selectedColorPresetID
        case selectedTextPresetID
        case contentMode
        case videoFilePath
        case videoTrimStartSeconds
        case videoTrimEndSeconds
        case videoMuteAudio
        case localizedCopies
        case activeLanguage
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        devicePreset = try container.decode(DevicePreset.self, forKey: .devicePreset)
        titleText = try container.decode(String.self, forKey: .titleText)
        subtitleText = try container.decode(String.self, forKey: .subtitleText)
        backgroundColor = try container.decode(CodableColor.self, forKey: .backgroundColor)
        gradientSecondColor = try container.decodeIfPresent(CodableColor.self, forKey: .gradientSecondColor)
        useGradientBackground = try container.decode(Bool.self, forKey: .useGradientBackground)
        gradientDirection = try container.decodeIfPresent(GradientDirection.self, forKey: .gradientDirection) ?? .topLeftToBottomRight
        screenshotPNGData = try container.decodeIfPresent(Data.self, forKey: .screenshotPNGData)
        imageScale = try container.decode(Double.self, forKey: .imageScale)
        imageOffsetX = try container.decode(Double.self, forKey: .imageOffsetX)
        imageOffsetY = try container.decode(Double.self, forKey: .imageOffsetY)
        frameEnabled = try container.decodeIfPresent(Bool.self, forKey: .frameEnabled) ?? false
        frameStyleID = try container.decodeIfPresent(String.self, forKey: .frameStyleID) ?? DeviceFrameStyle.none.id
        autoMatchFrameEnabled = try container.decodeIfPresent(Bool.self, forKey: .autoMatchFrameEnabled) ?? false
        manualFrameStyleID = try container.decodeIfPresent(String.self, forKey: .manualFrameStyleID)
        frameScale = try container.decodeIfPresent(Double.self, forKey: .frameScale) ?? 1
        frameShadowEnabled = try container.decodeIfPresent(Bool.self, forKey: .frameShadowEnabled) ?? true
        frameCornerRadius = try container.decodeIfPresent(Double.self, forKey: .frameCornerRadius) ?? DeviceFrameStyle.none.defaultCornerRadius
        titleFontName = try container.decodeIfPresent(String.self, forKey: .titleFontName) ?? "System"
        subtitleFontName = try container.decodeIfPresent(String.self, forKey: .subtitleFontName) ?? "System"
        titleFontSize = try container.decodeIfPresent(Double.self, forKey: .titleFontSize) ?? TemplateStyle.defaultStyle.titleFontSize
        subtitleFontSize = try container.decodeIfPresent(Double.self, forKey: .subtitleFontSize) ?? TemplateStyle.defaultStyle.subtitleFontSize
        titleColor = try container.decodeIfPresent(CodableColor.self, forKey: .titleColor) ?? CodableColor(color: .white)
        subtitleColor = try container.decodeIfPresent(CodableColor.self, forKey: .subtitleColor) ?? CodableColor(color: .white.opacity(0.9))
        titleWeight = try container.decodeIfPresent(TemplateFontWeight.self, forKey: .titleWeight) ?? .bold
        subtitleWeight = try container.decodeIfPresent(TemplateFontWeight.self, forKey: .subtitleWeight) ?? .medium
        titleYOffset = try container.decodeIfPresent(Double.self, forKey: .titleYOffset) ?? 0
        subtitleYOffset = try container.decodeIfPresent(Double.self, forKey: .subtitleYOffset) ?? 0
        selectedTemplateName = try container.decodeIfPresent(String.self, forKey: .selectedTemplateName)
        selectedColorPresetID = try container.decodeIfPresent(String.self, forKey: .selectedColorPresetID)
        selectedTextPresetID = try container.decodeIfPresent(String.self, forKey: .selectedTextPresetID)
        contentMode = try container.decodeIfPresent(PageContentMode.self, forKey: .contentMode) ?? .screenshot
        videoFilePath = try container.decodeIfPresent(String.self, forKey: .videoFilePath)
        videoTrimStartSeconds = try container.decodeIfPresent(Double.self, forKey: .videoTrimStartSeconds) ?? 0
        videoTrimEndSeconds = try container.decodeIfPresent(Double.self, forKey: .videoTrimEndSeconds)
        videoMuteAudio = try container.decodeIfPresent(Bool.self, forKey: .videoMuteAudio) ?? false
        localizedCopies = try container.decodeIfPresent([LocalizedCopy].self, forKey: .localizedCopies) ?? []
        activeLanguage = try container.decodeIfPresent(LocalizationLanguage.self, forKey: .activeLanguage) ?? .english
    }
}
