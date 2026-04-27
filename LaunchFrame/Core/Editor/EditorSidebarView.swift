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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: UIConstants.sectionSpacing) {
                Text("LaunchFrame")
                    .font(.title2.bold())
                    .foregroundStyle(AppTheme.primaryText)

                VStack(alignment: .leading, spacing: 10) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            showProjectSection.toggle()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "folder")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTheme.accentBlue)
                                .frame(width: 14)
                            Text("Project")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(AppTheme.primaryText)
                            Spacer()
                            Image(systemName: showProjectSection ? "chevron.down" : "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)

                    if showProjectSection {
                        projectSectionContent
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppTheme.panelBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AppTheme.panelBorder, lineWidth: 1)
                )

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showDeviceSection,
                        content: {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker("Device preset", selection: viewModel.selectedPresetBinding) {
                            ForEach(DevicePreset.allCases) { preset in
                                Text("\(preset.familyName) · \(preset.displayName)")
                                    .tag(preset)
                            }
                        }
                        .pickerStyle(.menu)
                        .disabled(!viewModel.hasSelectedPage)

                        Text("Orientation: \(viewModel.selectedPreset.size.width > viewModel.selectedPreset.size.height ? "Landscape" : "Portrait")")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(viewModel.selectedPreset.resolutionLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        DisclosureGroup("Device frame", isExpanded: $showDeviceFrameSection) {
                            deviceFrameSection
                                .padding(.top, 6)
                        }
                    }
                    .padding(.top, 8)
                        },
                        label: { mainSectionHeader("Device", systemImage: "iphone.gen3", accent: AppTheme.sectionDevice) }
                    )
                }, accent: AppTheme.sectionDevice)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showWorkspaceSection,
                        content: {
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
                    .padding(.top, 8)
                        },
                        label: { mainSectionHeader("Workspace", systemImage: "square.grid.2x2", accent: AppTheme.sectionWorkspace) }
                    )
                }, accent: AppTheme.sectionWorkspace)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showContentSection,
                        content: {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker("Mode", selection: viewModel.contentModeBinding) {
                            ForEach(PageContentMode.allCases) { mode in
                                Text(mode == .screenshot ? "Screenshot" : "Video").tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .disabled(!viewModel.hasSelectedPage)

                        if viewModel.contentModeBinding.wrappedValue == .screenshot {
                            Button("Import Image") {
                                viewModel.selectImageFromDisk()
                            }
                            .help(TooltipStrings.Editor.importImage)
                            .disabled(!viewModel.hasSelectedPage)
                        } else {
                            Button("Import Video") {
                                viewModel.selectVideoFromDisk()
                            }
                            .disabled(!viewModel.hasSelectedPage)

                            HStack(spacing: 8) {
                                Button(viewModel.isActiveVideoPlaying ? "Pause" : "Play") {
                                    viewModel.toggleVideoPlayback()
                                }
                                .disabled(!viewModel.hasSelectedVideoFile)

                                Button("Restart") {
                                    viewModel.restartVideoPlayback()
                                }
                                .disabled(!viewModel.hasSelectedVideoFile)
                            }

                            let durationMax = max(viewModel.totalVideoDuration, 0)
                            if durationMax > 0 {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("Trim Start")
                                        Spacer()
                                        Text(String(format: "%.2fs", viewModel.videoTrimStartBinding.wrappedValue))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Slider(value: viewModel.videoTrimStartBinding, in: 0...durationMax)
                                        .disabled(!viewModel.hasSelectedVideoFile)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text("Trim End")
                                        Spacer()
                                        Text(String(format: "%.2fs", viewModel.videoTrimEndBinding.wrappedValue))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Slider(value: viewModel.videoTrimEndBinding, in: 0...durationMax)
                                        .disabled(!viewModel.hasSelectedVideoFile)
                                }
                            }

                            Text("Duration: \(viewModel.effectiveVideoDurationLabel)")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            Toggle("Mute audio", isOn: viewModel.videoMuteAudioBinding)
                                .disabled(!viewModel.hasSelectedVideoFile)
                        }

                        TextField("Title", text: viewModel.titleTextBinding)
                            .help(TooltipStrings.Editor.titleField)
                            .disabled(!viewModel.hasSelectedPage)
                        TextField("Subtitle", text: viewModel.subtitleTextBinding)
                            .help(TooltipStrings.Editor.subtitleField)
                            .disabled(!viewModel.hasSelectedPage)

                        DisclosureGroup("Localization", isExpanded: $showLocalizationSection) {
                            localizationSection
                                .padding(.top, 6)
                        }

                        DisclosureGroup("Text Presets", isExpanded: $showTextPresetsSection) {
                            textPresetsSection
                                .padding(.top, 6)
                        }
                    }
                    .padding(.top, 8)
                        },
                        label: { mainSectionHeader("Content", systemImage: "text.alignleft", accent: AppTheme.sectionContent) }
                    )
                }, accent: AppTheme.sectionContent)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showDesignSection,
                        content: {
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

                        DisclosureGroup(
                            isExpanded: $showTypographySection,
                            content: {
                                typographySection
                                    .padding(.top, 6)
                            },
                            label: { secondarySubsectionHeader("Typography", systemImage: "textformat", accent: AppTheme.sectionDesign) }
                        )
                    }
                    .padding(.top, 8)
                    .tint(AppTheme.sectionDesign)
                        },
                        label: { mainSectionHeader("Design", systemImage: "paintpalette", accent: AppTheme.sectionDesign) }
                    )
                }, accent: AppTheme.sectionDesign)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showPositionSizeSection,
                        content: {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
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

                        HStack(spacing: 8) {
                            Button("Fit Width") { viewModel.fitImageToWidth() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                            Button("Fit Height") { viewModel.fitImageToHeight() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                        }

                        HStack(spacing: 8) {
                            Button("Center") { viewModel.centerImage() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                            Button("Reset") { viewModel.resetImageTransform() }
                                .disabled(!viewModel.hasSelectedPage || viewModel.importedImage == nil)
                        }
                    }
                        },
                        label: { mainSectionHeader("Position & Size", systemImage: "arrow.up.left.and.arrow.down.right", accent: AppTheme.sectionPositionSize) }
                    )
                }, accent: AppTheme.sectionPositionSize)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showExportSection,
                        content: {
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

                        Button("Export selected page PNG") {
                            viewModel.exportPNG()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.exportPageAccent)
                        .help(TooltipStrings.Export.exportPNG)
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
                        .help(TooltipStrings.Export.exportAllPages)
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
                        .disabled(!viewModel.canExportAllSets)

                        if viewModel.contentModeBinding.wrappedValue == .video {
                            Button("Export App Preview Video") {
                                viewModel.exportAppPreviewVideo()
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.exportVideoAccent)
                            .disabled(!viewModel.canExportSelectedVideo)
                        }

                        Text("Exports use selected profile settings.")
                            .font(.caption2)
                            .foregroundStyle(AppTheme.mutedText)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .tint(AppTheme.sectionExport)
                        },
                        label: { mainSectionHeader("Export", systemImage: "square.and.arrow.up", accent: AppTheme.sectionExport) }
                    )
                }, accent: AppTheme.sectionExport)

                sectionCard(content: {
                    DisclosureGroup(
                        isExpanded: $showFinalCheckSection,
                        content: {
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
                                    ForEach(viewModel.validationIssuesForProject.prefix(12)) { issue in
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
                                        .foregroundStyle(.secondary)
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
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.top, 6)
                        }
                    }
                    .tint(AppTheme.sectionFinalCheck)
                        },
                        label: { mainSectionHeader("Final Check", systemImage: "checklist", accent: AppTheme.sectionFinalCheck) }
                    )
                }, accent: AppTheme.sectionFinalCheck)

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
        .foregroundStyle(AppTheme.primaryText)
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

    private func sectionCard<Content: View>(
        @ViewBuilder content: () -> Content,
        accent: Color = AppTheme.accent
    ) -> some View {
        content()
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

    private func mainSectionHeader(_ title: String, systemImage: String, accent: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 14)

            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .tracking(0.2)
                .foregroundStyle(AppTheme.primaryText)
        }
        .padding(.vertical, 2)
        .overlay(alignment: .bottomLeading) {
            Rectangle()
                .fill(accent.opacity(0.5))
                .frame(height: 1)
                .offset(y: 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
            VStack(alignment: .leading, spacing: 8) {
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
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.panelBackgroundElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("Project Status")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)

                if let currentURL = viewModel.currentProjectURL {
                    Text("Current: \(currentURL.lastPathComponent)")
                        .font(.caption)
                        .foregroundStyle(AppTheme.primaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("Current: Unsaved project")
                        .font(.caption)
                        .foregroundStyle(AppTheme.primaryText)
                }

                HStack(spacing: 6) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 7))
                        .foregroundStyle(viewModel.hasUnsavedChanges ? AppTheme.warning : AppTheme.success)
                    Text(viewModel.hasUnsavedChanges ? "Unsaved changes" : "All changes saved")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(viewModel.hasUnsavedChanges ? AppTheme.warning : AppTheme.success)
                }

                if let lastSaved = viewModel.lastSavedDate {
                    Text("Saved: \(lastSaved.formatted(date: .omitted, time: .shortened))")
                        .font(.caption2)
                        .foregroundStyle(AppTheme.mutedText)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.panelBackgroundElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )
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
                Button("Duplicate") { viewModel.duplicateSelectedAppProfile() }
                    .disabled(viewModel.selectedAppProfile == nil)
                Button("Delete") { viewModel.deleteSelectedAppProfile() }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.error)
                    .disabled(viewModel.availableAppProfiles.count <= 1 || viewModel.selectedAppProfile == nil)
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
            ColorPicker("Color", selection: viewModel.backgroundColorBinding)
                .disabled(!viewModel.hasSelectedPage)
            Toggle("Gradient", isOn: viewModel.gradientBinding)
                .disabled(!viewModel.hasSelectedPage)
            if viewModel.gradientBinding.wrappedValue {
                ColorPicker("Gradient second color", selection: viewModel.gradientSecondColorBinding)
                    .disabled(!viewModel.hasSelectedPage)
            }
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
                    .foregroundStyle(.secondary)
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
                    .foregroundStyle(.secondary)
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
}
