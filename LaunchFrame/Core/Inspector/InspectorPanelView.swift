import SwiftUI

struct InspectorPanelView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel

    @State private var showAppearanceSection = true
    @State private var showSelectionSection = true
    @State private var showCanvasSection = true
    @State private var showStylingSection = true
    @State private var showVideoSection = true
    @State private var showExportReadinessSection = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: InspectorStyle.cardSpacing) {
                inspectorTitle

                projectStatusCard

                InspectorSectionCard(
                    title: "Appearance",
                    systemImage: "circle.lefthalf.filled",
                    accent: AppTheme.sectionDevice,
                    isExpanded: $showAppearanceSection
                ) {
                    InspectorSubcard(title: "Theme") {
                        Picker("Appearance", selection: $viewModel.appearancePreference) {
                            ForEach(LaunchFrameViewModel.AppearancePreference.allCases) { preference in
                                Text(preference.displayName).tag(preference)
                            }
                        }
                        .pickerStyle(.segmented)

                        InspectorInfoRow(label: "Current", value: currentThemeStatus)
                    }
                }

                InspectorSectionCard(
                    title: "Selection",
                    systemImage: "cursorarrow.rays",
                    accent: AppTheme.sectionProject,
                    isExpanded: $showSelectionSection
                ) {
                    InspectorSubcard(title: "Current Selection") {
                        InspectorInfoRow(label: "Set", value: viewModel.selectedSetName)
                        InspectorInfoRow(label: "Page", value: viewModel.selectedPageName)
                        InspectorInfoRow(label: "Content mode", value: currentContentModeLabel)
                    }
                }

                InspectorSectionCard(
                    title: "Canvas",
                    systemImage: "rectangle.dashed",
                    accent: AppTheme.sectionPositionSize,
                    isExpanded: $showCanvasSection
                ) {
                    InspectorSubcard(title: "Device") {
                        InspectorInfoRow(label: "Preset", value: viewModel.selectedPreset.displayName)
                        InspectorInfoRow(label: "Dimensions", value: viewModel.selectedPreset.resolutionLabel)
                    }
                    InspectorSubcard(title: "Image Position") {
                        InspectorInfoRow(label: "Scale", value: String(format: "%.2f", selectedPage?.imageScale ?? 1))
                        InspectorInfoRow(label: "X", value: String(format: "%.1f", selectedPage?.imageOffsetX ?? 0))
                        InspectorInfoRow(label: "Y", value: String(format: "%.1f", selectedPage?.imageOffsetY ?? 0))
                    }
                }

                InspectorSectionCard(
                    title: "Styling",
                    systemImage: "wand.and.stars",
                    accent: AppTheme.sectionDesign,
                    isExpanded: $showStylingSection
                ) {
                    InspectorSubcard(title: "Applied Styles") {
                        InspectorInfoRow(label: "Template", value: viewModel.selectedTemplate.displayName)
                        InspectorInfoRow(label: "Color preset", value: viewModel.selectedColorPreset.displayName)
                        InspectorInfoRow(label: "Text preset", value: viewModel.selectedTextPreset.displayName)
                        InspectorInfoRow(label: "Typography", value: typographySummary)
                        InspectorInfoRow(label: "Frame style", value: viewModel.effectiveFrameStyle.displayName)
                    }
                }

                InspectorSectionCard(
                    title: "Export Readiness",
                    systemImage: "checkmark.seal",
                    accent: exportAccent,
                    isExpanded: $showExportReadinessSection
                ) {
                    InspectorSubcard(title: "Validation") {
                        InspectorInfoRow(label: "Profile", value: viewModel.selectedExportProfile.displayName)
                        HStack(spacing: 6) {
                            InspectorBadge(text: "Errors \(errorCount)", tint: AppTheme.error)
                            InspectorBadge(text: "Warnings \(warningCount)", tint: AppTheme.warning)
                            if errorCount == 0 && warningCount == 0 {
                                InspectorBadge(text: "Ready", tint: AppTheme.success)
                            }
                        }
                        InspectorInfoRow(label: "Status", value: validationStatusLabel)
                    }
                }

                if selectedPage?.contentMode == .video {
                    InspectorSectionCard(
                        title: "Video Info",
                        systemImage: "film",
                        accent: AppTheme.sectionContent,
                        isExpanded: $showVideoSection
                    ) {
                        InspectorSubcard(title: "Playback") {
                            InspectorInfoRow(label: "Duration", value: viewModel.effectiveVideoDurationLabel)
                            InspectorInfoRow(
                                label: "Trim range",
                                value: "\(formattedSeconds(selectedPage?.videoTrimStartSeconds ?? 0)) - \(formattedSeconds(selectedPage?.videoTrimEndSeconds ?? viewModel.totalVideoDuration))"
                            )
                            InspectorInfoRow(label: "Mute", value: (selectedPage?.videoMuteAudio ?? false) ? "On" : "Off")
                        }
                        InspectorSubcard(title: "Video File") {
                            InspectorInfoRow(label: "Status", value: viewModel.hasSelectedVideoFile ? "Available" : "Missing")
                            InspectorInfoRow(label: "File", value: viewModel.selectedVideoURL?.lastPathComponent ?? "None")
                        }
                    }
                }
            }
            .padding(InspectorStyle.panelPadding)
        }
        .background(AppTheme.sidebarBackground)
    }

    private var selectedPage: ScreenshotPage? {
        viewModel.selectedPage
    }

    private var inspectorTitle: some View {
        HStack(spacing: 8) {
            Image(systemName: "sidebar.right")
                .font(.system(size: UIConstants.iconSizeLarge, weight: .semibold))
                .foregroundStyle(AppTheme.sectionProject)
            Text("Inspector")
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.primaryText)
            Spacer()
        }
        .padding(.horizontal, UIConstants.cardPadding)
        .padding(.vertical, UIConstants.innerCardPadding)
        .background(
            RoundedRectangle(cornerRadius: InspectorStyle.cardCornerRadius)
                .fill(AppTheme.cardBackgroundElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: InspectorStyle.cardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }

    private var currentContentModeLabel: String {
        switch selectedPage?.contentMode {
        case .screenshot:
            return "Screenshot"
        case .video:
            return "Video"
        case .none:
            return "None"
        }
    }

    private var projectStatusCard: some View {
        InspectorCardContainer {
            VStack(alignment: .leading, spacing: InspectorStyle.headerSpacing) {
                InspectorSectionHeader(
                    title: "Project Status",
                    systemImage: "externaldrive.fill.badge.checkmark",
                    accent: AppTheme.sectionProject,
                    isExpanded: nil
                )

                VStack(alignment: .leading, spacing: InspectorStyle.groupSpacing) {
                    InspectorInfoRow(label: "Current", value: currentProjectDisplayName)

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("State")
                            .font(.caption)
                            .foregroundStyle(AppTheme.mutedText)
                        Spacer(minLength: 8)
                        HStack(spacing: 6) {
                            Circle()
                                .fill(projectSaveStateColor)
                                .frame(width: 7, height: 7)
                            Text(projectSaveStateLabel)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(projectSaveStateColor)
                        }
                    }

                    if let lastSaved = viewModel.lastSavedDate {
                        InspectorInfoRow(
                            label: "Last saved",
                            value: lastSaved.formatted(date: .omitted, time: .shortened)
                        )
                    }
                }
                .padding(InspectorStyle.subcardPadding)
                .background(
                    RoundedRectangle(cornerRadius: InspectorStyle.subcardCornerRadius)
                        .fill(AppTheme.cardBackgroundElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: InspectorStyle.subcardCornerRadius)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )
            }
        }
    }

    private var currentProjectDisplayName: String {
        viewModel.currentProjectURL?.lastPathComponent ?? "Unsaved project"
    }

    private var projectSaveStateLabel: String {
        viewModel.hasUnsavedChanges ? "Unsaved changes" : "All changes saved"
    }

    private var projectSaveStateColor: Color {
        viewModel.hasUnsavedChanges ? AppTheme.warning : AppTheme.success
    }

    private var validationStatusLabel: String {
        let projectIssues = viewModel.validationIssuesForProject
        let errorCount = projectIssues.filter { $0.severity == .error }.count
        let warningCount = projectIssues.filter { $0.severity == .warning }.count

        if errorCount > 0 {
            return "\(errorCount) error(s), \(warningCount) warning(s)"
        }
        if warningCount > 0 {
            return "\(warningCount) warning(s)"
        }
        return "Ready"
    }

    private var currentThemeStatus: String {
        switch viewModel.appearancePreference {
        case .auto: return "Auto (system)"
        case .dark: return "Dark"
        case .light: return "Light"
        }
    }

    private var typographySummary: String {
        guard let page = selectedPage else { return "Default" }
        return "\(page.titleFontName) / \(page.subtitleFontName)"
    }

    private var errorCount: Int {
        viewModel.validationIssuesForProject.filter { $0.severity == .error }.count
    }

    private var warningCount: Int {
        viewModel.validationIssuesForProject.filter { $0.severity == .warning }.count
    }

    private var exportAccent: Color {
        errorCount > 0 ? AppTheme.warning : AppTheme.sectionExport
    }

    private func formattedSeconds(_ value: Double) -> String {
        String(format: "%.2fs", max(value, 0))
    }
}

private enum InspectorStyle {
    static let panelPadding: CGFloat = UIConstants.panelCompactPadding
    static let cardSpacing: CGFloat = UIConstants.panelCompactPadding
    static let cardPadding: CGFloat = UIConstants.cardPadding
    static let cardCornerRadius: CGFloat = UIConstants.cardCornerRadius

    static let headerSpacing: CGFloat = 8

    static let subcardPadding: CGFloat = UIConstants.innerCardPadding
    static let subcardCornerRadius: CGFloat = UIConstants.innerCardCornerRadius
    static let groupSpacing: CGFloat = 8
    static let cardShadowOpacity: Double = UIConstants.shadowOpacitySoft
}

private struct InspectorSectionCard<Content: View>: View {
    let title: String
    let systemImage: String
    let accent: Color
    @Binding var isExpanded: Bool
    @ViewBuilder var content: Content

    var body: some View {
        InspectorCardContainer {
            VStack(alignment: .leading, spacing: InspectorStyle.headerSpacing) {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isExpanded.toggle()
                    }
                } label: {
                    InspectorSectionHeader(
                        title: title,
                        systemImage: systemImage,
                        accent: accent,
                        isExpanded: isExpanded
                    )
                }
                .buttonStyle(.plain)

                if isExpanded {
                    VStack(alignment: .leading, spacing: InspectorStyle.groupSpacing) {
                        content
                    }
                }
            }
        }
    }
}

private struct InspectorCardContainer<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(InspectorStyle.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: InspectorStyle.cardCornerRadius)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: InspectorStyle.cardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(InspectorStyle.cardShadowOpacity), radius: UIConstants.shadowRadiusMedium, x: 0, y: 4)
    }
}

private struct InspectorSectionHeader: View {
    let title: String
    let systemImage: String
    let accent: Color
    let isExpanded: Bool?

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: UIConstants.iconSizeMedium, weight: .bold))
                .foregroundStyle(accent)
                .frame(width: UIConstants.iconSizeLarge)
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
            Spacer(minLength: 6)
            if let isExpanded {
                Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                    .font(.system(size: UIConstants.iconSizeSmall, weight: .semibold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(.vertical, 2)
        .overlay(alignment: .bottomLeading) {
            Capsule()
                .fill(accent.opacity(0.32))
                .frame(width: 34, height: 2)
                .offset(y: 4)
        }
    }
}

private struct InspectorSubcard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.35)
                .foregroundStyle(AppTheme.secondaryText)
            content
        }
        .padding(InspectorStyle.subcardPadding)
        .background(
            RoundedRectangle(cornerRadius: InspectorStyle.subcardCornerRadius)
                .fill(AppTheme.panelBackgroundElevated.opacity(0.95))
        )
        .overlay(
            RoundedRectangle(cornerRadius: InspectorStyle.subcardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }
}

private struct InspectorInfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.mutedText)
                .lineLimit(1)
                .minimumScaleFactor(0.9)
            Spacer(minLength: 10)
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
                .truncationMode(.tail)
        }
    }
}

private struct InspectorBadge: View {
    let text: String
    let tint: Color

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(tint.opacity(0.16))
            .overlay(
                Capsule()
                    .stroke(tint.opacity(0.45), lineWidth: 1)
            )
            .clipShape(Capsule())
    }
}
