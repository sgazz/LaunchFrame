import SwiftUI

struct ColorPreset: Identifiable, Hashable {
    let id: String
    let displayName: String
    let backgroundColor: Color
    let gradientSecondColor: Color?
    let useGradientBackground: Bool
    let titleColor: Color
    let subtitleColor: Color
    let accentColor: Color?
    let recommendedFor: String

    static let all: [ColorPreset] = [
        ColorPreset(
            id: "clean-white",
            displayName: "Clean White",
            backgroundColor: Color(red: 0.97, green: 0.98, blue: 0.99),
            gradientSecondColor: nil,
            useGradientBackground: false,
            titleColor: Color.black.opacity(0.92),
            subtitleColor: Color.black.opacity(0.72),
            accentColor: Color(red: 0.21, green: 0.45, blue: 0.93),
            recommendedFor: "Utility and productivity apps"
        ),
        ColorPreset(
            id: "soft-paper",
            displayName: "Soft Paper",
            backgroundColor: Color(red: 0.97, green: 0.94, blue: 0.88),
            gradientSecondColor: nil,
            useGradientBackground: false,
            titleColor: Color(red: 0.16, green: 0.16, blue: 0.17),
            subtitleColor: Color(red: 0.33, green: 0.33, blue: 0.35),
            accentColor: Color(red: 0.59, green: 0.47, blue: 0.35),
            recommendedFor: "Lifestyle and journaling screens"
        ),
        ColorPreset(
            id: "dark-graphite",
            displayName: "Dark Graphite",
            backgroundColor: Color(red: 0.10, green: 0.11, blue: 0.13),
            gradientSecondColor: nil,
            useGradientBackground: false,
            titleColor: Color.white,
            subtitleColor: Color.white.opacity(0.78),
            accentColor: Color(red: 0.51, green: 0.68, blue: 0.98),
            recommendedFor: "Premium dark style presentations"
        ),
        ColorPreset(
            id: "apple-blue-calm",
            displayName: "Apple Blue Calm",
            backgroundColor: Color(red: 0.32, green: 0.55, blue: 0.93),
            gradientSecondColor: Color(red: 0.20, green: 0.38, blue: 0.82),
            useGradientBackground: true,
            titleColor: Color.white,
            subtitleColor: Color(red: 0.88, green: 0.93, blue: 1.0),
            accentColor: Color(red: 0.75, green: 0.86, blue: 1.0),
            recommendedFor: "Calm modern App Store pages"
        ),
        ColorPreset(
            id: "purple-premium",
            displayName: "Purple Premium",
            backgroundColor: Color(red: 0.31, green: 0.18, blue: 0.56),
            gradientSecondColor: Color(red: 0.18, green: 0.11, blue: 0.38),
            useGradientBackground: true,
            titleColor: Color.white,
            subtitleColor: Color(red: 0.86, green: 0.78, blue: 0.98),
            accentColor: Color(red: 0.76, green: 0.59, blue: 0.95),
            recommendedFor: "Premium SaaS and finance visuals"
        ),
        ColorPreset(
            id: "medical-tech",
            displayName: "Medical Tech",
            backgroundColor: Color(red: 0.07, green: 0.16, blue: 0.29),
            gradientSecondColor: nil,
            useGradientBackground: false,
            titleColor: Color.white,
            subtitleColor: Color(red: 0.66, green: 0.87, blue: 0.98),
            accentColor: Color(red: 0.35, green: 0.73, blue: 0.92),
            recommendedFor: "Healthcare and B2B product shots"
        ),
        ColorPreset(
            id: "game-neon",
            displayName: "Game Neon",
            backgroundColor: Color(red: 0.07, green: 0.04, blue: 0.14),
            gradientSecondColor: Color(red: 0.03, green: 0.02, blue: 0.09),
            useGradientBackground: true,
            titleColor: Color.white,
            subtitleColor: Color(red: 0.43, green: 1.0, blue: 0.92),
            accentColor: Color(red: 1.0, green: 0.35, blue: 0.87),
            recommendedFor: "Games and high-energy promotions"
        ),
        ColorPreset(
            id: "warm-sunset",
            displayName: "Warm Sunset",
            backgroundColor: Color(red: 0.93, green: 0.49, blue: 0.36),
            gradientSecondColor: Color(red: 0.98, green: 0.66, blue: 0.42),
            useGradientBackground: true,
            titleColor: Color(red: 0.17, green: 0.14, blue: 0.13),
            subtitleColor: Color(red: 0.29, green: 0.23, blue: 0.21),
            accentColor: Color(red: 0.71, green: 0.17, blue: 0.34),
            recommendedFor: "Travel, lifestyle and campaign shots"
        ),
        ColorPreset(
            id: "minimal-gray",
            displayName: "Minimal Gray",
            backgroundColor: Color(red: 0.90, green: 0.91, blue: 0.93),
            gradientSecondColor: nil,
            useGradientBackground: false,
            titleColor: Color.black.opacity(0.9),
            subtitleColor: Color.black.opacity(0.6),
            accentColor: Color(red: 0.35, green: 0.39, blue: 0.47),
            recommendedFor: "Clean minimalist presentation"
        ),
        ColorPreset(
            id: "focus-green",
            displayName: "Focus Green",
            backgroundColor: Color(red: 0.59, green: 0.86, blue: 0.72),
            gradientSecondColor: Color(red: 0.39, green: 0.69, blue: 0.56),
            useGradientBackground: true,
            titleColor: Color(red: 0.10, green: 0.21, blue: 0.16),
            subtitleColor: Color(red: 0.19, green: 0.31, blue: 0.25),
            accentColor: Color(red: 0.11, green: 0.45, blue: 0.24),
            recommendedFor: "Wellness and productivity pages"
        )
    ]

    static let defaultPreset = all[0]
}
