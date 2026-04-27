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
            VStack(alignment: .leading, spacing: 12) {
                Text("Inspector")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .padding(.bottom, 4)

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
            .padding(12)
        }
        .background(AppTheme.sidebarBackground)
    }

    private var selectedPage: ScreenshotPage? {
        viewModel.selectedPage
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

private struct InspectorSectionCard<Content: View>: View {
    let title: String
    let systemImage: String
    let accent: Color
    @Binding var isExpanded: Bool
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 8) {
                    content
                }
                .padding(.top, 6)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: systemImage)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(accent)
                        .frame(width: 14)
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AppTheme.primaryText)
                }
                .overlay(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(accent.opacity(0.45))
                        .frame(height: 1)
                        .offset(y: 4)
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.panelBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.panelBorder, lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(accent.opacity(0.85))
                .frame(width: 3)
                .padding(.vertical, 8)
                .padding(.leading, 2)
        }
    }
}

private struct InspectorSubcard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.35)
                .foregroundStyle(AppTheme.mutedText)
            content
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(AppTheme.panelBackground.opacity(0.72))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(AppTheme.panelBorder, lineWidth: 1)
        )
    }
}

private struct InspectorInfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Spacer(minLength: 8)
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.trailing)
                .lineLimit(1)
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
