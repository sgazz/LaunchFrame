import SwiftUI
import AppKit

enum AppTheme {
    private static func adaptive(dark: NSColor, light: NSColor) -> Color {
        Color(
            nsColor: NSColor(
                name: nil,
                dynamicProvider: { appearance in
                    let best = appearance.bestMatch(from: [.darkAqua, .aqua])
                    return best == .darkAqua ? dark : light
                }
            )
        )
    }

    // Base surfaces
    static let appBackground = adaptive(
        dark: NSColor(calibratedRed: 0.07, green: 0.08, blue: 0.10, alpha: 1),
        light: NSColor(calibratedRed: 0.95, green: 0.96, blue: 0.98, alpha: 1)
    )
    static let sidebarBackground = adaptive(
        dark: NSColor(calibratedRed: 0.10, green: 0.11, blue: 0.14, alpha: 1),
        light: NSColor(calibratedRed: 0.93, green: 0.95, blue: 0.97, alpha: 1)
    )
    static let panelBackground = adaptive(
        dark: NSColor(calibratedRed: 0.13, green: 0.14, blue: 0.18, alpha: 1),
        light: NSColor(calibratedRed: 0.98, green: 0.985, blue: 0.995, alpha: 1)
    )
    static let panelBackgroundElevated = adaptive(
        dark: NSColor(calibratedRed: 0.16, green: 0.17, blue: 0.22, alpha: 1),
        light: NSColor(calibratedRed: 1.0, green: 1.0, blue: 1.0, alpha: 1)
    )
    static let panelBorder = adaptive(
        dark: NSColor.white.withAlphaComponent(0.10),
        light: NSColor.black.withAlphaComponent(0.10)
    )
    static let panelHoverBackground = adaptive(
        dark: NSColor.white.withAlphaComponent(0.05),
        light: NSColor.black.withAlphaComponent(0.04)
    )

    // Shared semantic aliases for consistent styling usage
    static let cardBorder = panelBorder
    static let cardBackground = panelBackground
    static let cardBackgroundElevated = panelBackgroundElevated
    static let canvasWorkspaceBackground = adaptive(
        dark: NSColor(calibratedRed: 0.09, green: 0.10, blue: 0.13, alpha: 1),
        light: NSColor(calibratedRed: 0.92, green: 0.94, blue: 0.97, alpha: 1)
    )

    // Typography
    static let primaryText = adaptive(
        dark: NSColor.white.withAlphaComponent(0.96),
        light: NSColor.black.withAlphaComponent(0.90)
    )
    static let secondaryText = adaptive(
        dark: NSColor.white.withAlphaComponent(0.72),
        light: NSColor.black.withAlphaComponent(0.64)
    )
    static let mutedText = adaptive(
        dark: NSColor.white.withAlphaComponent(0.52),
        light: NSColor.black.withAlphaComponent(0.48)
    )

    static let accent = Color(red: 0.44, green: 0.62, blue: 0.96)
    static let accentSoft = Color(red: 0.33, green: 0.45, blue: 0.68)

    static let success = Color(red: 0.48, green: 0.75, blue: 0.58)
    static let warning = Color(red: 0.88, green: 0.66, blue: 0.33)
    static let error = Color(red: 0.90, green: 0.42, blue: 0.44)

    // Section accents
    static let sectionProject = Color(red: 0.36, green: 0.58, blue: 0.98)       // blue
    static let sectionDevice = Color(red: 0.32, green: 0.78, blue: 0.88)        // cyan
    static let sectionWorkspace = Color(red: 0.66, green: 0.50, blue: 0.95)     // purple
    static let sectionContent = Color(red: 0.95, green: 0.62, blue: 0.34)       // orange
    static let sectionDesign = Color(red: 0.88, green: 0.50, blue: 0.82)        // pink/purple
    static let sectionPositionSize = Color(red: 0.50, green: 0.78, blue: 0.56)  // green
    static let sectionExport = Color(red: 0.66, green: 0.50, blue: 0.95)        // purple/action
    static let sectionFinalCheck = Color(red: 0.90, green: 0.70, blue: 0.34)    // amber

    // Typography accents
    static let typographyTitleAccent = Color(red: 0.75, green: 0.65, blue: 0.96)    // lavender
    static let typographySubtitleAccent = Color(red: 0.52, green: 0.72, blue: 0.96) // soft blue

    // Export action accents
    static let accentBlue = sectionProject
    static let exportPageAccent = sectionProject
    static let exportSetAccent = sectionWorkspace
    static let exportAllAccent = Color(red: 0.58, green: 0.43, blue: 0.88)
    static let exportVideoAccent = Color(red: 0.90, green: 0.46, blue: 0.56) // pink/red
}
