import SwiftUI

struct InspectorPanelView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel

    @State private var showSelectionSection = true
    @State private var showCanvasSection = true
    @State private var showStylingSection = true
    @State private var showExportSection = true
    @State private var showVideoSection = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Inspector")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .padding(.bottom, 4)

                card {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "circle.lefthalf.filled")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(AppTheme.secondaryText)
                            Text("Appearance")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(AppTheme.primaryText)
                        }

                        Picker("Appearance", selection: $viewModel.appearancePreference) {
                            ForEach(LaunchFrameViewModel.AppearancePreference.allCases) { preference in
                                Text(preference.displayName).tag(preference)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                card {
                    DisclosureGroup("Selection", isExpanded: $showSelectionSection) {
                        infoRow("Set", viewModel.selectedSetName)
                        infoRow("Page", viewModel.selectedPageName)
                        infoRow("Content", currentContentModeLabel)
                    }
                }

                card {
                    DisclosureGroup("Canvas", isExpanded: $showCanvasSection) {
                        infoRow("Device", viewModel.selectedPreset.displayName)
                        infoRow("Dimensions", viewModel.selectedPreset.resolutionLabel)
                        infoRow("Scale", String(format: "%.2f", selectedPage?.imageScale ?? 1))
                        infoRow("Position X", String(format: "%.1f", selectedPage?.imageOffsetX ?? 0))
                        infoRow("Position Y", String(format: "%.1f", selectedPage?.imageOffsetY ?? 0))
                    }
                }

                card {
                    DisclosureGroup("Styling", isExpanded: $showStylingSection) {
                        infoRow("Template", viewModel.selectedTemplate.displayName)
                        infoRow("Color preset", viewModel.selectedColorPreset.displayName)
                        infoRow("Text preset", viewModel.selectedTextPreset.displayName)
                        infoRow("Frame style", viewModel.effectiveFrameStyle.displayName)
                    }
                }

                card {
                    DisclosureGroup("Export", isExpanded: $showExportSection) {
                        infoRow("Profile", viewModel.selectedExportProfile.displayName)
                        infoRow("Validation", validationStatusLabel)
                    }
                }

                if selectedPage?.contentMode == .video {
                    card {
                        DisclosureGroup("Video", isExpanded: $showVideoSection) {
                            infoRow("Duration", viewModel.effectiveVideoDurationLabel)
                            infoRow(
                                "Trim range",
                                "\(formattedSeconds(selectedPage?.videoTrimStartSeconds ?? 0)) - \(formattedSeconds(selectedPage?.videoTrimEndSeconds ?? viewModel.totalVideoDuration))"
                            )
                            infoRow("Mute", (selectedPage?.videoMuteAudio ?? false) ? "On" : "Off")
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

    private func formattedSeconds(_ value: Double) -> String {
        String(format: "%.2fs", max(value, 0))
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Spacer(minLength: 8)
            Text(value)
                .font(.caption.weight(.medium))
                .foregroundStyle(AppTheme.primaryText)
                .multilineTextAlignment(.trailing)
                .lineLimit(2)
        }
        .padding(.top, 2)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(AppTheme.panelBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )
    }
}
