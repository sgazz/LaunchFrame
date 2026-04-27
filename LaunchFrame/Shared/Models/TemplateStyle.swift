import SwiftUI

enum TemplateFontWeight: String, Codable, CaseIterable {
    case ultraLight
    case light
    case regular
    case medium
    case semibold
    case bold
    case heavy
    case black

    var swiftUIFontWeight: Font.Weight {
        switch self {
        case .ultraLight: return .ultraLight
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        }
    }

    var displayName: String {
        switch self {
        case .ultraLight: return "Ultra light"
        case .light: return "Light"
        case .regular: return "Regular"
        case .medium: return "Medium"
        case .semibold: return "Semibold"
        case .bold: return "Bold"
        case .heavy: return "Heavy"
        case .black: return "Black"
        }
    }
}

struct TemplateStyle: Identifiable, Hashable {
    let id: String
    let displayName: String
    let backgroundColor: Color
    let useGradientBackground: Bool
    let titleFontSize: Double
    let subtitleFontSize: Double
    let titleWeight: TemplateFontWeight
    let subtitleWeight: TemplateFontWeight
    let titleColor: Color
    let subtitleColor: Color
    let gradientSecondColor: Color?
    let titleFontName: String?
    let subtitleFontName: String?
    let titleYOffset: Double
    let subtitleYOffset: Double
    let defaultImageScale: Double
    let defaultImageOffsetX: Double
    let defaultImageOffsetY: Double

    static let all: [TemplateStyle] = [
        TemplateStyle(
            id: "minimal-light",
            displayName: "Minimal Light",
            backgroundColor: Color(red: 0.93, green: 0.95, blue: 0.98),
            useGradientBackground: false,
            titleFontSize: 44,
            subtitleFontSize: 22,
            titleWeight: .semibold,
            subtitleWeight: .regular,
            titleColor: Color.black.opacity(0.9),
            subtitleColor: Color.black.opacity(0.75),
            gradientSecondColor: nil,
            titleFontName: nil,
            subtitleFontName: nil,
            titleYOffset: 0,
            subtitleYOffset: 0,
            defaultImageScale: 1,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 0
        ),
        TemplateStyle(
            id: "dark-premium",
            displayName: "Dark Premium",
            backgroundColor: Color(red: 0.11, green: 0.12, blue: 0.16),
            useGradientBackground: true,
            titleFontSize: 46,
            subtitleFontSize: 23,
            titleWeight: .bold,
            subtitleWeight: .medium,
            titleColor: .white,
            subtitleColor: Color.white.opacity(0.9),
            gradientSecondColor: Color(red: 0.08, green: 0.09, blue: 0.13),
            titleFontName: nil,
            subtitleFontName: nil,
            titleYOffset: -4,
            subtitleYOffset: -2,
            defaultImageScale: 1.02,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 6
        ),
        TemplateStyle(
            id: "purple-glow",
            displayName: "Purple Glow",
            backgroundColor: Color(red: 0.42, green: 0.24, blue: 0.79),
            useGradientBackground: true,
            titleFontSize: 48,
            subtitleFontSize: 24,
            titleWeight: .black,
            subtitleWeight: .medium,
            titleColor: .white,
            subtitleColor: Color.white.opacity(0.9),
            gradientSecondColor: Color(red: 0.21, green: 0.12, blue: 0.43),
            titleFontName: nil,
            subtitleFontName: nil,
            titleYOffset: -8,
            subtitleYOffset: -2,
            defaultImageScale: 1.08,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 10
        ),
        TemplateStyle(
            id: "paper-calm",
            displayName: "Paper Calm",
            backgroundColor: Color(red: 0.98, green: 0.96, blue: 0.90),
            useGradientBackground: false,
            titleFontSize: 42,
            subtitleFontSize: 21,
            titleWeight: .semibold,
            subtitleWeight: .regular,
            titleColor: Color.black.opacity(0.88),
            subtitleColor: Color.black.opacity(0.72),
            gradientSecondColor: nil,
            titleFontName: "Georgia",
            subtitleFontName: "Georgia",
            titleYOffset: 2,
            subtitleYOffset: 2,
            defaultImageScale: 0.98,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 0
        ),
        TemplateStyle(
            id: "medical-tech",
            displayName: "Medical Tech",
            backgroundColor: Color(red: 0.12, green: 0.53, blue: 0.75),
            useGradientBackground: true,
            titleFontSize: 45,
            subtitleFontSize: 22,
            titleWeight: .bold,
            subtitleWeight: .regular,
            titleColor: .white,
            subtitleColor: Color.white.opacity(0.9),
            gradientSecondColor: Color(red: 0.09, green: 0.31, blue: 0.48),
            titleFontName: nil,
            subtitleFontName: nil,
            titleYOffset: -3,
            subtitleYOffset: 0,
            defaultImageScale: 1.03,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 8
        ),
        TemplateStyle(
            id: "game-neon",
            displayName: "Game Neon",
            backgroundColor: Color(red: 0.05, green: 0.06, blue: 0.15),
            useGradientBackground: true,
            titleFontSize: 50,
            subtitleFontSize: 24,
            titleWeight: .black,
            subtitleWeight: .semibold,
            titleColor: Color(red: 0.66, green: 0.97, blue: 1.0),
            subtitleColor: Color(red: 1.0, green: 0.43, blue: 0.89),
            gradientSecondColor: Color(red: 0.03, green: 0.03, blue: 0.09),
            titleFontName: "Futura",
            subtitleFontName: nil,
            titleYOffset: -10,
            subtitleYOffset: -4,
            defaultImageScale: 1.12,
            defaultImageOffsetX: 0,
            defaultImageOffsetY: 14
        )
    ]

    static let defaultStyle = all[0]

    static func displayName(forID id: String?) -> String {
        guard let id else { return defaultStyle.displayName }
        return all.first(where: { $0.id == id })?.displayName ?? defaultStyle.displayName
    }
}
