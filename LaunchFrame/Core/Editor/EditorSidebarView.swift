import SwiftUI

struct EditorSidebarView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    @State private var showProjectSection = true
    @State private var showDeviceSection = true
    @State private var showWorkspaceSection = true
    @State private var showContentSection = true
    @State private var showDesignSection = true
    @State private var showPositionSizeSection = true
    @State private var showExportSection = true
    @State private var showFinalCheckSection = true
    @State private var showAppProfileDetailsSection = false
    @State private var showLocalizationSection = false
    @State private var showTextPresetsSection = false
    @State private var showTemplateSection = true
    @State private var showBackgroundSection = true
    @State private var showColorPresetsSection = true
    @State private var showTypographySection = true
    @State private var showDeviceFrameSection = true
    @State private var showChecklistSection = true
    @State private var showLastExportReportSection = false
    @State private var showExportAllPagesIssueConfirmation = false
    @State private var showExportAllSetsIssueConfirmation = false
    @State private var showContentAdvancedSection = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: UIConstants.sectionSpacing) {
                sidebarTitle

                modernSidebarSection(
                    isExpanded: $showProjectSection,
                    title: "Project",
                    systemImage: "folder",
                    iconColor: AppTheme.sectionProject
                ) {
                    projectSectionContent
                }

                modernSidebarSection(
                    isExpanded: $showDeviceSection,
                    title: "Device",
                    systemImage: "iphone.gen3",
                    iconColor: AppTheme.sectionDevice
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker("Device preset", selection: viewModel.selectedPresetBinding) {
                            ForEach(DevicePreset.allCases) { preset in
                                Text(preset.displayName)
                                    .tag(preset)
                            }
                        }
                        .pickerStyle(.menu)
                        .disabled(!viewModel.hasSelectedPage)

                        Text("Orientation: \(viewModel.selectedPreset.size.width > viewModel.selectedPreset.size.height ? "Landscape" : "Portrait")")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)

                        Text(viewModel.selectedPreset.resolutionLabel)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)

                        if !viewModel.selectedPreset.associatedDeviceHints.isEmpty {
                            Text("Devices: \(viewModel.selectedPreset.associatedDeviceHints.joined(separator: ", "))")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        DisclosureGroup("Device frame", isExpanded: $showDeviceFrameSection) {
                            deviceFrameSection
                                .padding(.top, 6)
                        }
                    }
                }

                modernSidebarSection(
                    isExpanded: $showWorkspaceSection,
                    title: "Workspace",
                    systemImage: "square.grid.2x2",
                    iconColor: AppTheme.sectionWorkspace
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        SetListView(viewModel: viewModel, showContainer: false)
                            .padding(.top, 2)

                        PageListView(viewModel: viewModel, showContainer: false)
                            .padding(.top, 4)

                        Picker(
                            "App Profile",
                            selection: Binding(
                                get: { viewModel.selectedAppProfileID },
                                set: { newValue in
                                    guard let newValue else { return }
                                    viewModel.selectAppProfile(id: newValue)
                                }
                            )
                        ) {
                            ForEach(viewModel.availableAppProfiles) { profile in
                                Text(profile.displayName).tag(Optional(profile.id))
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.AppProfiles.picker)

                        DisclosureGroup("App Profile Details", isExpanded: $showAppProfileDetailsSection) {
                            appProfileDetails
                                .padding(.top, 6)
                        }
                    }
                }

                modernSidebarSection(
                    isExpanded: $showContentSection,
                    title: "Content",
                    systemImage: "text.alignleft",
                    iconColor: AppTheme.sectionContent
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Text("Core Content")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)

                        Picker("Mode", selection: viewModel.contentModeBinding) {
                            ForEach(PageContentMode.allCases) { mode in
                                Text(mode == .screenshot ? "Screenshot" : "Video").tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .disabled(!viewModel.hasSelectedPage)
                        .help(viewModel.hasSelectedPage ? "Choose what you are editing: screenshot image or video clip." : "Select a page in Workspace first.")

                        Text(
                            viewModel.contentModeBinding.wrappedValue == .screenshot
                            ? "Screenshot mode: import a static image for the selected page."
                            : "Video mode: import a video file and set trim range."
                        )
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)

                        if viewModel.contentModeBinding.wrappedValue == .screenshot {
                            Button("Import Image") {
                                viewModel.selectImageFromDisk()
                            }
                            .help(viewModel.hasSelectedPage ? TooltipStrings.Editor.importImage : "Select a page in Workspace first.")
                            .disabled(!viewModel.hasSelectedPage)
                        } else {
                            Button("Import Video") {
                                viewModel.selectVideoFromDisk()
                            }
                            .disabled(!viewModel.hasSelectedPage)
                            .help(viewModel.hasSelectedPage ? "Import a .mov or .mp4 file for the selected page." : "Select a page in Workspace first.")
                        }

                        TextField("Title", text: viewModel.titleTextBinding)
                            .help(TooltipStrings.Editor.titleField)
                            .disabled(!viewModel.hasSelectedPage)
                        TextField("Subtitle", text: viewModel.subtitleTextBinding)
                            .help(TooltipStrings.Editor.subtitleField)
                            .disabled(!viewModel.hasSelectedPage)

                        DisclosureGroup("Advanced Content Controls", isExpanded: $showContentAdvancedSection) {
                            VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                                if viewModel.contentModeBinding.wrappedValue == .video {
                                    if viewModel.hasSelectedVideoFile {
                                        HStack(spacing: 8) {
                                            Button(viewModel.isActiveVideoPlaying ? "Pause" : "Play") {
                                                viewModel.toggleVideoPlayback()
                                            }
                                            .disabled(!viewModel.hasSelectedVideoFile)
                                            .help(viewModel.hasSelectedVideoFile ? "Play or pause the imported video preview." : "Import a video first.")

                                            Button("Restart") {
                                                viewModel.restartVideoPlayback()
                                            }
                                            .disabled(!viewModel.hasSelectedVideoFile)
                                            .help(viewModel.hasSelectedVideoFile ? "Restart playback from trim start." : "Import a video first.")
                                        }

                                        let durationMax = max(viewModel.totalVideoDuration, 0)
                                        if durationMax > 0 {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Text("Trim Start")
                                                    Spacer()
                                                    Text(String(format: "%.2fs", viewModel.videoTrimStartBinding.wrappedValue))
                                                        .font(.caption)
                                                        .foregroundStyle(AppTheme.secondaryText)
                                                }
                                                Slider(value: viewModel.videoTrimStartBinding, in: 0...durationMax)
                                                    .disabled(!viewModel.hasSelectedVideoFile)
                                                    .help(viewModel.hasSelectedVideoFile ? "Set where video preview should begin." : "Import a video first.")
                                            }

                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack {
                                                    Text("Trim End")
                                                    Spacer()
                                                    Text(String(format: "%.2fs", viewModel.videoTrimEndBinding.wrappedValue))
                                                        .font(.caption)
                                                        .foregroundStyle(AppTheme.secondaryText)
                                                }
                                                Slider(value: viewModel.videoTrimEndBinding, in: 0...durationMax)
                                                    .disabled(!viewModel.hasSelectedVideoFile)
                                                    .help(viewModel.hasSelectedVideoFile ? "Set where video preview should end." : "Import a video first.")
                                            }
                                        }

                                        Text("Duration: \(viewModel.effectiveVideoDurationLabel)")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)

                                        Toggle("Mute audio", isOn: viewModel.videoMuteAudioBinding)
                                            .disabled(!viewModel.hasSelectedVideoFile)
                                            .help(viewModel.hasSelectedVideoFile ? "Mute or keep audio in the exported app preview video." : "Import a video first.")
                                    } else {
                                        Text("To unlock video controls:\n1) Keep Mode on Video\n2) Click Import Video\n3) Choose a .mov or .mp4 file")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .padding(8)
                                            .background(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(AppTheme.cardBackgroundElevated.opacity(0.75))
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(AppTheme.cardBorder, lineWidth: 1)
                                            )
                                    }
                                }

                                DisclosureGroup("Localization", isExpanded: $showLocalizationSection) {
                                    localizationSection
                                        .padding(.top, 6)
                                }

                                DisclosureGroup("Text Presets", isExpanded: $showTextPresetsSection) {
                                    textPresetsSection
                                        .padding(.top, 6)
                                }
                            }
                            .padding(.top, 6)
                        }
                    }
                }

                modernSidebarSection(
                    isExpanded: $showDesignSection,
                    title: "Design",
                    systemImage: "paintpalette",
                    iconColor: AppTheme.sectionDesign
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        DisclosureGroup("Template Style", isExpanded: $showTemplateSection) {
                            templateSection
                                .padding(.top, 6)
                        }

                        DisclosureGroup("Color Presets", isExpanded: $showColorPresetsSection) {
                            colorPresetsSection
                                .padding(.top, 6)
                        }

                        DisclosureGroup("Background", isExpanded: $showBackgroundSection) {
                            backgroundSection
                                .padding(.top, 6)
                        }

                        Divider()
                            .overlay(AppTheme.panelBorder)
                            .padding(.top, 2)

                        elevatedGroup {
                            DisclosureGroup(
                                isExpanded: $showTypographySection,
                                content: {
                                    typographySection
                                        .padding(.top, 6)
                                },
                                label: { secondarySubsectionHeader("Typography", systemImage: "textformat", accent: AppTheme.sectionDesign) }
                            )
                        }
                    }
                    .tint(AppTheme.sectionDesign)
                }

                modernSidebarSection(
                    isExpanded: $showPositionSizeSection,
                    title: "Position & Size",
                    systemImage: "arrow.up.left.and.arrow.down.right",
                    iconColor: AppTheme.sectionPositionSize
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Text("Manual Transform")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)

                        labeledSlider(
                            label: "Scale",
                            value: viewModel.imageScaleBinding,
                            range: UIConstants.minImageScale...UIConstants.maxImageScale,
                            format: "%.2f",
                            helpText: TooltipStrings.Editor.scaleSlider,
                            isDisabled: !viewModel.hasSelectedPage
                        )

                        labeledSlider(
                            label: "X",
                            value: viewModel.imageOffsetXBinding,
                            range: UIConstants.minOffset...UIConstants.maxOffset,
                            format: "%.0f",
                            helpText: TooltipStrings.Editor.xSlider,
                            isDisabled: !viewModel.hasSelectedPage
                        )

                        labeledSlider(
                            label: "Y",
                            value: viewModel.imageOffsetYBinding,
                            range: UIConstants.minOffset...UIConstants.maxOffset,
                            format: "%.0f",
                            helpText: TooltipStrings.Editor.ySlider,
                            isDisabled: !viewModel.hasSelectedPage
                        )

                        Text("Quick Fit Actions")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.top, 2)

                        HStack(spacing: 8) {
                            Button("Fit Width") { viewModel.fitImageToWidth() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                                .help("Adjusts scale to match canvas width. Keeps current X/Y offset.")
                            Button("Fit Height") { viewModel.fitImageToHeight() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                                .help("Adjusts scale to match canvas height. Keeps current X/Y offset.")
                        }

                        HStack(spacing: 8) {
                            Button("Center") { viewModel.centerImage() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                                .help("Resets X/Y offsets to center while keeping current scale.")
                            Button("Reset") { viewModel.resetImageTransform() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                                .help("Resets both scale and position to defaults.")
                        }

                        Text("Fit controls update scale; manual sliders fine-tune final position and size.")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.secondaryText)
                            .fixedSize(horizontal: false, vertical: true)

                        switch imageVisibilityState {
                        case .none:
                            EmptyView()
                        case .inside:
                            Label("Image is fully inside the visible canvas.", systemImage: "checkmark.circle")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.success)
                        case .partial:
                            Label("Image is partially outside the canvas bounds.", systemImage: "exclamationmark.triangle")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.warning)
                        case .outside:
                            Label("Image is outside the canvas bounds.", systemImage: "xmark.octagon")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.error)
                        }
                    }
                }

                modernSidebarSection(
                    isExpanded: $showExportSection,
                    title: "Export",
                    systemImage: "square.and.arrow.up",
                    iconColor: AppTheme.sectionExport
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker(
                            "Export Profile",
                            selection: Binding(
                                get: { viewModel.selectedExportProfileID },
                                set: { viewModel.selectedExportProfileID = $0 }
                            )
                        ) {
                            ForEach(viewModel.availableExportProfiles) { profile in
                                Text(profile.displayName).tag(profile.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.Export.profilePicker)

                        elevatedGroup {
                            HStack(spacing: 8) {
                                Label(exportPreflightTitle, systemImage: exportPreflightSymbol)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(exportPreflightColor)
                                Spacer(minLength: 0)
                                Text("E: \(exportPreflightErrorCount)  W: \(exportPreflightWarningCount)")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(AppTheme.secondaryText)
                            }

                            Text("Run preflight before bulk export to catch naming, sizing, and content issues.")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)

                            Button("Run Export Preflight") {
                                viewModel.runValidation()
                            }
                            .buttonStyle(.bordered)
                            .tint(AppTheme.accentSoft)
                        }

                        Button("Export selected page PNG") {
                            viewModel.exportPNG()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.exportPageAccent)
                        .help(
                            viewModel.canExportSelectedPage
                            ? TooltipStrings.Export.exportPNG
                            : "Select a page in Workspace before exporting a single PNG."
                        )
                        .disabled(!viewModel.canExportSelectedPage)

                        Button("Export all pages in set") {
                            viewModel.runValidation()
                            if viewModel.hasBlockingValidationErrors {
                                showExportAllPagesIssueConfirmation = true
                            } else {
                                viewModel.exportAllPages()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.exportSetAccent)
                        .help(
                            viewModel.canExportAllPagesInSet
                            ? TooltipStrings.Export.exportAllPages
                            : "The selected set has no pages to export."
                        )
                        .disabled(!viewModel.canExportAllPagesInSet)

                        Button("Export all sets") {
                            viewModel.runValidation()
                            if viewModel.hasBlockingValidationErrors {
                                showExportAllSetsIssueConfirmation = true
                            } else {
                                viewModel.exportAllSets()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.exportAllAccent)
                        .help(
                            viewModel.canExportAllSets
                            ? "Export all sets using the selected profile."
                            : "Create at least one set before exporting all sets."
                        )
                        .disabled(!viewModel.canExportAllSets)

                        if viewModel.contentModeBinding.wrappedValue == .video {
                            Button("Export App Preview Video") {
                                viewModel.exportAppPreviewVideo()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.exportVideoAccent)
                            .help(
                                viewModel.canExportSelectedVideo
                                ? "Export the selected page as App Preview video."
                                : "Import a video file in Content section first."
                            )
                            .disabled(!viewModel.canExportSelectedVideo)
                        }

                        Text("Exports use selected profile settings.")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .tint(AppTheme.sectionExport)
                }

                modernSidebarSection(
                    isExpanded: $showFinalCheckSection,
                    title: "Final Check",
                    systemImage: "checklist",
                    iconColor: AppTheme.sectionFinalCheck
                ) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        DisclosureGroup("Checklist", isExpanded: $showChecklistSection) {
                            VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                                HStack(spacing: 8) {
                                    Text("Errors: \(errorCount(in: viewModel.validationIssuesForProject))")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(AppTheme.error)
                                    Text("Warnings: \(warningCount(in: viewModel.validationIssuesForProject))")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(AppTheme.warning)
                                }

                                Button("Run Checklist") {
                                    viewModel.runValidation()
                                }
                                .buttonStyle(.bordered)
                                .tint(AppTheme.accentSoft)

                                if viewModel.validationIssuesForProject.isEmpty {
                                    Text("No validation issues.")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.success)
                                } else {
                                    validationIssueGroup(
                                        title: "Fix First (Errors)",
                                        issues: projectErrorIssues,
                                        color: AppTheme.error
                                    )
                                    validationIssueGroup(
                                        title: "Then Review (Warnings)",
                                        issues: projectWarningIssues,
                                        color: AppTheme.warning
                                    )
                                    validationIssueGroup(
                                        title: "Optional Improvements (Info)",
                                        issues: projectInfoIssues,
                                        color: AppTheme.secondaryText
                                    )
                                }
                            }
                            .padding(.top, 6)
                        }

                        DisclosureGroup("Last Export Report", isExpanded: $showLastExportReportSection) {
                            VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                                if let report = viewModel.latestExportReport {
                                    Text("Date: \(report.exportDate.formatted(date: .numeric, time: .shortened))")
                                        .font(.caption)
                                    Text("Type: \(report.exportType.displayName)")
                                        .font(.caption)
                                    Text("Output: \(report.outputFolderPath)")
                                        .font(.caption2)
                                        .foregroundStyle(AppTheme.secondaryText)
                                    Text("Files: \(report.exportedFiles.count)")
                                        .font(.caption.weight(.semibold))

                                    if !report.warnings.isEmpty {
                                        Text("Warnings: \(report.warnings.joined(separator: "; "))")
                                            .font(.caption2)
                                            .foregroundStyle(AppTheme.warning)
                                    }
                                    if !report.errors.isEmpty {
                                        Text("Errors: \(report.errors.joined(separator: "; "))")
                                            .font(.caption2)
                                            .foregroundStyle(AppTheme.error)
                                    }

                                    HStack(spacing: 8) {
                                        Button("Reveal Output Folder in Finder") {
                                            viewModel.revealLatestExportFolderInFinder()
                                        }
                                        Button("Copy Report Summary") {
                                            viewModel.copyLatestExportReportSummary()
                                        }
                                    }
                                } else {
                                    Text("No export report yet.")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                            .padding(.top, 6)
                        }
                    }
                    .tint(AppTheme.sectionFinalCheck)
                }

                if !viewModel.statusMessage.isEmpty {
                    Text(viewModel.statusMessage)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                        .padding(.top, 4)
                }
            }
            .padding(UIConstants.panelPadding)
        }
        .background(AppTheme.sidebarBackground)
        .tint(AppTheme.accent)
        .frame(width: UIConstants.sidebarWidth)
        .alert("This export has issues. Continue anyway?", isPresented: $showExportAllPagesIssueConfirmation) {
            Button("Continue", role: .destructive) {
                viewModel.exportAllPages()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Checklist found blocking errors for this export.")
        }
        .alert("This export has issues. Continue anyway?", isPresented: $showExportAllSetsIssueConfirmation) {
            Button("Continue", role: .destructive) {
                viewModel.exportAllSets()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Checklist found blocking errors for this export.")
        }
    }

    private var sidebarTitle: some View {
        HStack(spacing: 8) {
            Image(systemName: "slider.horizontal.3")
                .font(.system(size: UIConstants.iconSizeLarge, weight: .semibold))
                .foregroundStyle(AppTheme.accentBlue)
            Text("LaunchFrame")
                .font(.title3.weight(.bold))
                .foregroundStyle(AppTheme.primaryText)
            Spacer()
        }
        .padding(.horizontal, UIConstants.cardPadding)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                .fill(AppTheme.cardBackgroundElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }

    private func modernSidebarSection<Content: View>(
        isExpanded: Binding<Bool>,
        title: String,
        systemImage: String,
        iconColor: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    isExpanded.wrappedValue.toggle()
                }
            } label: {
                modernSectionHeader(
                    title,
                    systemImage: systemImage,
                    iconColor: iconColor,
                    isExpanded: isExpanded.wrappedValue
                )
            }
            .buttonStyle(.plain)

            if isExpanded.wrappedValue {
                content()
            }
        }
        .padding(UIConstants.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }

    private func modernSectionHeader(
        _ title: String,
        systemImage: String,
        iconColor: Color,
        isExpanded: Bool
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: UIConstants.iconSizeMedium, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: UIConstants.iconSizeLarge)

            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)

            Spacer()

            Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                .font(.system(size: UIConstants.iconSizeSmall, weight: .semibold))
                .foregroundStyle(AppTheme.secondaryText)
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func elevatedGroup<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            content()
        }
        .padding(UIConstants.cardPadding)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                .fill(AppTheme.cardBackgroundElevated)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
    }

    private func secondarySubsectionHeader(_ title: String, systemImage: String, accent: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(accent)
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.primaryText)
        }
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func compactGroupHeader(_ title: String) -> some View {
        Text(title.uppercased())
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(title == "Title" ? AppTheme.typographyTitleAccent : AppTheme.typographySubtitleAccent)
            .textCase(.uppercase)
            .tracking(0.3)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var projectSectionContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            elevatedGroup {
                Text("Project Actions")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)

                VStack(alignment: .leading, spacing: 9) {
                    projectActionRow(
                        title: "New Project",
                        systemImage: "plus.square",
                        iconColor: AppTheme.sectionProject,
                        action: { viewModel.newProject() }
                    )
                    projectActionRow(
                        title: "Open Project...",
                        systemImage: "folder",
                        iconColor: AppTheme.sectionDevice,
                        action: { viewModel.openProject() }
                    )
                    projectActionRow(
                        title: "Save Project",
                        systemImage: "square.and.arrow.down",
                        iconColor: AppTheme.sectionExport,
                        action: { viewModel.saveProject() }
                    )
                    projectActionRow(
                        title: "Save Project As...",
                        systemImage: "pencil",
                        iconColor: AppTheme.sectionDesign,
                        action: { viewModel.saveProjectAs() }
                    )
                }
            }
        }
    }

    private func projectActionRow(
        title: String,
        systemImage: String,
        iconColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 20)
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var appProfileDetails: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            HStack(spacing: 8) {
                Button("Add") { viewModel.addAppProfile() }
                    .help("Create a new app profile preset.")
                Button("Duplicate") { viewModel.duplicateSelectedAppProfile() }
                    .disabled(viewModel.selectedAppProfile == nil)
                    .help(viewModel.selectedAppProfile == nil ? "Select an app profile first." : "Duplicate the currently selected app profile.")
                Button("Delete") { viewModel.deleteSelectedAppProfile() }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.error)
                    .disabled(viewModel.availableAppProfiles.count <= 1 || viewModel.selectedAppProfile == nil)
                    .help(
                        viewModel.availableAppProfiles.count <= 1
                        ? "At least one app profile must remain."
                        : (viewModel.selectedAppProfile == nil ? "Select an app profile first." : "Delete the selected app profile.")
                    )
            }

            TextField("App Name", text: viewModel.selectedAppProfileAppNameBinding)
            TextField("Display Name", text: viewModel.selectedAppProfileNameBinding)

            Picker("Default Color", selection: viewModel.selectedAppProfileColorPresetIDBinding) {
                Text("None").tag("")
                ForEach(viewModel.availableColorPresets) { preset in
                    Text(preset.displayName).tag(preset.id)
                }
            }
            .pickerStyle(.menu)

            Picker("Default Template", selection: viewModel.selectedAppProfileTemplateIDBinding) {
                Text("None").tag("")
                ForEach(viewModel.availableTemplates) { template in
                    Text(template.displayName).tag(template.id)
                }
            }
            .pickerStyle(.menu)

            Picker("Default Export", selection: viewModel.selectedAppProfileExportProfileIDBinding) {
                Text("None").tag("")
                ForEach(viewModel.availableExportProfiles) { profile in
                    Text(profile.displayName).tag(profile.id)
                }
            }
            .pickerStyle(.menu)

            Picker("Default Text Category", selection: viewModel.selectedAppProfileTextCategoryBinding) {
                Text("None").tag(Optional<TextPresetCategory>.none)
                ForEach(viewModel.availableTextPresetCategories) { category in
                    Text(category.rawValue).tag(Optional(category))
                }
            }
            .pickerStyle(.menu)

            TextField("Target Platforms", text: viewModel.selectedAppProfileTargetPlatformsBinding)
            TextField("Export Folder Hint", text: viewModel.selectedAppProfileExportFolderHintBinding)
            TextField("Notes", text: viewModel.selectedAppProfileNotesBinding, axis: .vertical)
                .lineLimit(2...4)

            HStack(spacing: 8) {
                Button("Apply to Current Set") {
                    viewModel.applySelectedAppProfileToCurrentSet()
                }
                Button("Apply to Selected Page") {
                    viewModel.applySelectedAppProfileToSelectedPage()
                }
            }
        }
    }

    private enum ImageVisibilityState {
        case none
        case inside
        case partial
        case outside
    }

    private var imageVisibilityState: ImageVisibilityState {
        guard let page = viewModel.selectedPage,
              let image = viewModel.importedImage else {
            return .none
        }

        let canvasSize = page.devicePreset.size
        guard canvasSize.width > 0, canvasSize.height > 0,
              image.size.width > 0, image.size.height > 0 else {
            return .none
        }

        let imageAspect = image.size.width / image.size.height
        let canvasAspect = canvasSize.width / canvasSize.height

        let baseSize: CGSize
        if imageAspect > canvasAspect {
            let width = canvasSize.width
            baseSize = CGSize(width: width, height: width / imageAspect)
        } else {
            let height = canvasSize.height
            baseSize = CGSize(width: height * imageAspect, height: height)
        }

        let scale = max(page.imageScale * page.frameScale, 0.0001)
        let finalSize = CGSize(width: baseSize.width * scale, height: baseSize.height * scale)

        let imageRect = CGRect(
            x: (canvasSize.width - finalSize.width) / 2 + page.imageOffsetX,
            y: (canvasSize.height - finalSize.height) / 2 + page.imageOffsetY,
            width: finalSize.width,
            height: finalSize.height
        )
        let canvasRect = CGRect(origin: .zero, size: canvasSize)
        let intersection = imageRect.intersection(canvasRect)

        if intersection.isNull || intersection.width <= 0 || intersection.height <= 0 {
            return .outside
        }

        let epsilon: CGFloat = 0.5
        let fullyInside =
            imageRect.minX >= canvasRect.minX - epsilon &&
            imageRect.maxX <= canvasRect.maxX + epsilon &&
            imageRect.minY >= canvasRect.minY - epsilon &&
            imageRect.maxY <= canvasRect.maxY + epsilon

        return fullyInside ? .inside : .partial
    }

    private var localizationSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Picker("Active language", selection: viewModel.activeLanguageBinding) {
                ForEach(viewModel.availableLocalizationLanguages) { language in
                    Text("\(language.displayName) (\(language.localeCode))").tag(language)
                }
            }
            .pickerStyle(.menu)
            .disabled(!viewModel.hasSelectedPage)

            TextField("Localized title", text: viewModel.localizedTitleBinding)
                .disabled(!viewModel.hasSelectedPage)
            TextField("Localized subtitle", text: viewModel.localizedSubtitleBinding)
                .disabled(!viewModel.hasSelectedPage)

            Button("Create Copy From Current Text") {
                viewModel.createActiveCopyFromCurrentText()
            }
            .disabled(!viewModel.hasSelectedPage)

            Button("Reset Active Language Copy") {
                viewModel.resetActiveLanguageCopy()
            }
            .disabled(!viewModel.hasSelectedPage)
        }
    }

    private var textPresetsSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Picker("Category", selection: $viewModel.selectedTextPresetCategory) {
                ForEach(viewModel.availableTextPresetCategories) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(.menu)
            .onChange(of: viewModel.selectedTextPresetCategory) { _, _ in
                viewModel.selectedTextPresetID = viewModel.filteredTextPresets.first?.id ?? ""
            }

            Picker(
                "Preset",
                selection: Binding(
                    get: { viewModel.selectedTextPresetID },
                    set: { viewModel.selectedTextPresetID = $0 }
                )
            ) {
                ForEach(viewModel.filteredTextPresets) { preset in
                    Text(preset.displayName).tag(preset.id)
                }
            }
            .pickerStyle(.menu)

            HStack(spacing: 8) {
                Button("Apply Text Preset") {
                    viewModel.applyTextPreset(viewModel.selectedTextPreset)
                }
            .buttonStyle(.bordered)
            .tint(AppTheme.accentSoft)
                .disabled(!viewModel.hasSelectedPage || viewModel.filteredTextPresets.isEmpty)

                Button("Random Preset") {
                    viewModel.applyRandomTextPresetInSelectedCategory()
                }
            .buttonStyle(.bordered)
            .tint(AppTheme.accentSoft)
                .disabled(!viewModel.hasSelectedPage || viewModel.filteredTextPresets.isEmpty)
            }
        }
    }

    private var templateSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Picker(
                "Template",
                selection: Binding(
                    get: { viewModel.selectedTemplateID },
                    set: { viewModel.selectedTemplateID = $0 }
                )
            ) {
                ForEach(viewModel.availableTemplates) { template in
                    Text(template.displayName).tag(template.id)
                }
            }
            .pickerStyle(.menu)
            .disabled(!viewModel.hasSelectedPage)

            Button("Apply Template") {
                viewModel.applyTemplate(viewModel.selectedTemplate)
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.accentSoft)
            .disabled(!viewModel.hasSelectedPage)
        }
    }

    private var backgroundSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            let gradientEnabled = viewModel.gradientBinding.wrappedValue

            ColorPicker("Color", selection: viewModel.backgroundColorBinding)
                .disabled(!viewModel.hasSelectedPage)
                .help("Base background color. When Gradient is enabled, this is the start color.")

            Toggle("Gradient", isOn: viewModel.gradientBinding)
                .disabled(!viewModel.hasSelectedPage)
                .help("Blend between base color and a second color.")

            ColorPicker("Gradient second color", selection: viewModel.gradientSecondColorBinding)
                .disabled(!viewModel.hasSelectedPage || !gradientEnabled)
                .help(
                    gradientEnabled
                    ? "Second color used for the gradient blend."
                    : "Enable Gradient to edit second color."
                )

            Picker("Gradient direction", selection: viewModel.gradientDirectionBinding) {
                ForEach(GradientDirection.allCases) { direction in
                    Text(direction.displayName).tag(direction)
                }
            }
            .pickerStyle(.menu)
            .disabled(!viewModel.hasSelectedPage || !gradientEnabled)
            .help(
                gradientEnabled
                ? "Control where the second gradient color is positioned."
                : "Enable Gradient to change direction."
            )

            Text(
                gradientEnabled
                ? "Gradient is active: Color -> Gradient second color (\(viewModel.gradientDirectionBinding.wrappedValue.displayName))."
                : "Solid background is active. Enable Gradient for two-color blend."
            )
            .font(.caption2)
            .foregroundStyle(AppTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var colorPresetsSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Picker(
                "Color preset",
                selection: Binding(
                    get: { viewModel.selectedColorPresetID },
                    set: { viewModel.selectedColorPresetID = $0 }
                )
            ) {
                ForEach(viewModel.availableColorPresets) { preset in
                    Text(preset.displayName).tag(preset.id)
                }
            }
            .pickerStyle(.menu)
            .disabled(!viewModel.hasSelectedPage)

            Button("Apply Color Preset") {
                viewModel.applyColorPreset(viewModel.selectedColorPreset)
            }
            .buttonStyle(.bordered)
            .tint(AppTheme.accentSoft)
            .disabled(!viewModel.hasSelectedPage)
        }
    }

    private var typographySection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            DisclosureGroup(
                content: {
                VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                    Picker("Font", selection: viewModel.titleFontNameBinding) {
                        ForEach(viewModel.availableFontNames, id: \.self) { fontName in
                            Text(fontName).tag(fontName)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(!viewModel.hasSelectedPage)

                    labeledSlider(
                        label: "Size",
                        value: viewModel.titleFontSizeBinding,
                        range: 18...110,
                        format: "%.0f",
                        helpText: TooltipStrings.Typography.titleSize,
                        isDisabled: !viewModel.hasSelectedPage
                    )

                    ColorPicker("Color", selection: viewModel.titleColorBinding)
                        .disabled(!viewModel.hasSelectedPage)

                    Picker("Weight", selection: viewModel.titleWeightBinding) {
                        ForEach(viewModel.availableFontWeights, id: \.self) { weight in
                            Text(weight.displayName).tag(weight)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(!viewModel.hasSelectedPage)

                    labeledSlider(
                        label: "Y offset",
                        value: viewModel.titleYOffsetBinding,
                        range: -300...300,
                        format: "%.0f",
                        helpText: TooltipStrings.Typography.titleYOffset,
                        isDisabled: !viewModel.hasSelectedPage
                    )
                }
                .padding(.top, 6)
                },
                label: { compactGroupHeader("Title") }
            )

            DisclosureGroup(
                content: {
                VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                    Picker("Font", selection: viewModel.subtitleFontNameBinding) {
                        ForEach(viewModel.availableFontNames, id: \.self) { fontName in
                            Text(fontName).tag(fontName)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(!viewModel.hasSelectedPage)

                    labeledSlider(
                        label: "Size",
                        value: viewModel.subtitleFontSizeBinding,
                        range: 14...90,
                        format: "%.0f",
                        helpText: TooltipStrings.Typography.subtitleSize,
                        isDisabled: !viewModel.hasSelectedPage
                    )

                    ColorPicker("Color", selection: viewModel.subtitleColorBinding)
                        .disabled(!viewModel.hasSelectedPage)

                    Picker("Weight", selection: viewModel.subtitleWeightBinding) {
                        ForEach(viewModel.availableFontWeights, id: \.self) { weight in
                            Text(weight.displayName).tag(weight)
                        }
                    }
                    .pickerStyle(.menu)
                    .disabled(!viewModel.hasSelectedPage)

                    labeledSlider(
                        label: "Y offset",
                        value: viewModel.subtitleYOffsetBinding,
                        range: -300...300,
                        format: "%.0f",
                        helpText: TooltipStrings.Typography.subtitleYOffset,
                        isDisabled: !viewModel.hasSelectedPage
                    )
                }
                .padding(.top, 6)
                },
                label: { compactGroupHeader("Subtitle") }
            )
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(AppTheme.panelBackground.opacity(0.72))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(AppTheme.panelBorder, lineWidth: 1)
        )
    }

    private var deviceFrameSection: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            Toggle("Enable frame", isOn: viewModel.frameEnabledBinding)
                .disabled(!viewModel.hasSelectedPage)

            Toggle("Auto match official frame", isOn: viewModel.autoMatchFrameEnabledBinding)
                .disabled(!viewModel.hasSelectedPage || !viewModel.frameEnabledBinding.wrappedValue)

            Picker("Manual override", selection: viewModel.frameStyleIDBinding) {
                ForEach(viewModel.availableFrameStyles) { frameStyle in
                    Text(frameStyle.displayName).tag(frameStyle.id)
                }
            }
            .pickerStyle(.menu)
            .disabled(
                !viewModel.hasSelectedPage ||
                !viewModel.frameEnabledBinding.wrappedValue ||
                viewModel.autoMatchFrameEnabledBinding.wrappedValue
            )

            if viewModel.frameEnabledBinding.wrappedValue && viewModel.autoMatchFrameEnabledBinding.wrappedValue {
                Text("Resolved frame: \(viewModel.effectiveFrameStyle.displayName)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            labeledSlider(
                label: "Frame scale",
                value: viewModel.frameScaleBinding,
                range: 0.7...1.5,
                format: "%.2f",
                helpText: TooltipStrings.DeviceFrame.scale,
                isDisabled: !viewModel.hasSelectedPage || !viewModel.frameEnabledBinding.wrappedValue
            )

            Toggle("Frame shadow", isOn: viewModel.frameShadowBinding)
                .disabled(!viewModel.hasSelectedPage || !viewModel.frameEnabledBinding.wrappedValue)

            labeledSlider(
                label: "Corner radius",
                value: viewModel.frameCornerRadiusBinding,
                range: 0...80,
                format: "%.0f",
                helpText: TooltipStrings.DeviceFrame.cornerRadius,
                isDisabled: !viewModel.hasSelectedPage || !viewModel.frameEnabledBinding.wrappedValue || !viewModel.usesGenericFrameStyle
            )
        }
    }

    private func labeledSlider(
        label: String,
        value: Binding<CGFloat>,
        range: ClosedRange<CGFloat>,
        format: String,
        helpText: String,
        isDisabled: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                Spacer()
                Text(String(format: format, value.wrappedValue))
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }

            Slider(value: value, in: range)
                .help(helpText)
                .disabled(isDisabled)
        }
        .help(helpText)
        .disabled(isDisabled)
    }

    private func errorCount(in issues: [ScreenshotValidationIssue]) -> Int {
        issues.filter { $0.severity == .error }.count
    }

    private func warningCount(in issues: [ScreenshotValidationIssue]) -> Int {
        issues.filter { $0.severity == .warning }.count
    }

    private func severityLabel(_ severity: ValidationSeverity) -> String {
        switch severity {
        case .error: return "[Error]"
        case .warning: return "[Warning]"
        case .info: return "[Info]"
        }
    }

    private var projectErrorIssues: [ScreenshotValidationIssue] {
        viewModel.validationIssuesForProject.filter { $0.severity == .error }
    }

    private var projectWarningIssues: [ScreenshotValidationIssue] {
        viewModel.validationIssuesForProject.filter { $0.severity == .warning }
    }

    private var projectInfoIssues: [ScreenshotValidationIssue] {
        viewModel.validationIssuesForProject.filter { $0.severity == .info }
    }

    @ViewBuilder
    private func validationIssueGroup(title: String, issues: [ScreenshotValidationIssue], color: Color) -> some View {
        if !issues.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(title) · \(issues.count)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)

                ForEach(issues) { issue in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(severityLabel(issue.severity)) \(issue.message)")
                            .font(.caption)
                        if let suggestion = issue.suggestedFix, !suggestion.isEmpty {
                            Text("Fix: \(suggestion)")
                                .font(.caption2)
                                .foregroundStyle(AppTheme.mutedText)
                        }
                    }
                    .padding(6)
                    .background(AppTheme.panelBackground.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(AppTheme.panelBorder, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
        }
    }

    private var exportPreflightErrorCount: Int {
        errorCount(in: viewModel.validationIssuesForProject)
    }

    private var exportPreflightWarningCount: Int {
        warningCount(in: viewModel.validationIssuesForProject)
    }

    private var exportPreflightTitle: String {
        exportPreflightErrorCount > 0 ? "Preflight: Blocking issues" : "Preflight: Ready"
    }

    private var exportPreflightSymbol: String {
        exportPreflightErrorCount > 0 ? "xmark.octagon" : "checkmark.shield"
    }

    private var exportPreflightColor: Color {
        exportPreflightErrorCount > 0 ? AppTheme.error : AppTheme.success
    }
}
