import SwiftUI

struct EditorSidebarView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    @State private var showSetsSection = true
    @State private var showPagesSection = true
    @State private var showAppProfilesSection = false
    @State private var showPageDetailsSection = false
    @State private var showTextContentSection = true
    @State private var showBackgroundSection = true
    @State private var showTextPresetsSection = false
    @State private var showColorPresetsSection = false
    @State private var showTemplateSection = false
    @State private var showTypographySection = false
    @State private var showDeviceFrameSection = false
    @State private var showChecklistSection = false
    @State private var showExportSection = true
    @State private var showExportAllPagesIssueConfirmation = false
    @State private var showExportAllSetsIssueConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: UIConstants.sectionSpacing) {
                Text("LaunchFrame")
                    .font(.title2.bold())

                DisclosureGroup("Screenshot Sets", isExpanded: $showSetsSection) {
                    SetListView(viewModel: viewModel, showContainer: false)
                        .padding(.top, 8)
                }

                DisclosureGroup("Pages", isExpanded: $showPagesSection) {
                    PageListView(viewModel: viewModel, showContainer: false)
                        .padding(.top, 8)
                }

                DisclosureGroup("App Profiles", isExpanded: $showAppProfilesSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker(
                            "Profile",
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

                        HStack(spacing: 8) {
                            Button("Add") { viewModel.addAppProfile() }
                                .help(TooltipStrings.AppProfiles.add)
                            Button("Duplicate") { viewModel.duplicateSelectedAppProfile() }
                                .help(TooltipStrings.AppProfiles.duplicate)
                                .disabled(viewModel.selectedAppProfile == nil)
                            Button("Delete") { viewModel.deleteSelectedAppProfile() }
                                .help(TooltipStrings.AppProfiles.delete)
                                .disabled(viewModel.availableAppProfiles.count <= 1 || viewModel.selectedAppProfile == nil)
                        }

                        TextField("App Name", text: viewModel.selectedAppProfileAppNameBinding)
                            .help(TooltipStrings.AppProfiles.appName)
                        TextField("Display Name", text: viewModel.selectedAppProfileNameBinding)
                            .help(TooltipStrings.AppProfiles.displayName)

                        Picker("Default Color", selection: viewModel.selectedAppProfileColorPresetIDBinding) {
                            Text("None").tag("")
                            ForEach(viewModel.availableColorPresets) { preset in
                                Text(preset.displayName).tag(preset.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.AppProfiles.color)

                        Picker("Default Template", selection: viewModel.selectedAppProfileTemplateIDBinding) {
                            Text("None").tag("")
                            ForEach(viewModel.availableTemplates) { template in
                                Text(template.displayName).tag(template.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.AppProfiles.template)

                        Picker("Default Export", selection: viewModel.selectedAppProfileExportProfileIDBinding) {
                            Text("None").tag("")
                            ForEach(viewModel.availableExportProfiles) { profile in
                                Text(profile.displayName).tag(profile.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.AppProfiles.exportProfile)

                        Picker("Default Text Category", selection: viewModel.selectedAppProfileTextCategoryBinding) {
                            Text("None").tag(Optional<TextPresetCategory>.none)
                            ForEach(viewModel.availableTextPresetCategories) { category in
                                Text(category.rawValue).tag(Optional(category))
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.AppProfiles.textCategory)

                        TextField("Target Platforms", text: viewModel.selectedAppProfileTargetPlatformsBinding)
                            .help(TooltipStrings.AppProfiles.targetPlatforms)
                        TextField("Export Folder Hint", text: viewModel.selectedAppProfileExportFolderHintBinding)
                            .help(TooltipStrings.AppProfiles.exportHint)
                        TextField("Notes", text: viewModel.selectedAppProfileNotesBinding, axis: .vertical)
                            .lineLimit(2...4)
                            .help(TooltipStrings.AppProfiles.notes)

                        HStack(spacing: 8) {
                            Button("Apply to Current Set") {
                                viewModel.applySelectedAppProfileToCurrentSet()
                            }
                            .help(TooltipStrings.AppProfiles.applySet)

                            Button("Apply to Selected Page") {
                                viewModel.applySelectedAppProfileToSelectedPage()
                            }
                            .help(TooltipStrings.AppProfiles.applyPage)
                        }
                    }
                    .padding(.top, 8)
                    .help(TooltipStrings.AppProfiles.section)
                }

                DisclosureGroup("Page Details", isExpanded: $showPageDetailsSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        TextField("Naziv stranice", text: viewModel.selectedPageNameBinding)
                            .help(TooltipStrings.Pages.pageNameField)
                            .disabled(!viewModel.canRenamePage)

                        Picker("Preset", selection: viewModel.selectedPresetBinding) {
                            ForEach(DevicePreset.allCases) { preset in
                                Text("\(preset.familyName) · \(preset.displayName)")
                                    .tag(preset)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.Editor.devicePresetPicker)
                        .disabled(!viewModel.hasSelectedPage)

                        Text(viewModel.selectedPreset.resolutionLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                DisclosureGroup("Text Content", isExpanded: $showTextContentSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        TextField("Title", text: viewModel.titleTextBinding)
                            .help(TooltipStrings.Editor.titleField)
                            .disabled(!viewModel.hasSelectedPage)
                        TextField("Subtitle", text: viewModel.subtitleTextBinding)
                            .help(TooltipStrings.Editor.subtitleField)
                            .disabled(!viewModel.hasSelectedPage)

                        Button("Uvezi sliku") {
                            viewModel.selectImageFromDisk()
                        }
                        .help(TooltipStrings.Editor.importImage)
                        .disabled(!viewModel.hasSelectedPage)
                    }
                }

                DisclosureGroup("Text Presets", isExpanded: $showTextPresetsSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Picker("Category", selection: $viewModel.selectedTextPresetCategory) {
                            ForEach(viewModel.availableTextPresetCategories) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.TextPresets.category)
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
                        .help(TooltipStrings.TextPresets.picker)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.selectedTextPreset.titleText)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(2)
                            Text(viewModel.selectedTextPreset.subtitleText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                            Text(viewModel.selectedTextPreset.recommendedFor)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(8)
                        .background(.thinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                        HStack(spacing: 8) {
                            Button("Apply Text Preset") {
                                viewModel.applyTextPreset(viewModel.selectedTextPreset)
                            }
                            .help(TooltipStrings.TextPresets.apply)
                            .disabled(!viewModel.hasSelectedPage || viewModel.filteredTextPresets.isEmpty)

                            Button("Random Preset") {
                                viewModel.applyRandomTextPresetInSelectedCategory()
                            }
                            .help(TooltipStrings.TextPresets.random)
                            .disabled(!viewModel.hasSelectedPage || viewModel.filteredTextPresets.isEmpty)
                        }
                    }
                    .help(TooltipStrings.TextPresets.section)
                }

                DisclosureGroup("Background", isExpanded: $showBackgroundSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        ColorPicker("Boja", selection: viewModel.backgroundColorBinding)
                            .help(TooltipStrings.Editor.backgroundColor)
                            .disabled(!viewModel.hasSelectedPage)
                        Toggle("Gradient", isOn: viewModel.gradientBinding)
                            .help(TooltipStrings.Editor.gradientToggle)
                            .disabled(!viewModel.hasSelectedPage)
                        if viewModel.gradientBinding.wrappedValue {
                            ColorPicker("Gradient second color", selection: viewModel.gradientSecondColorBinding)
                                .help("Choose the second gradient color")
                                .disabled(!viewModel.hasSelectedPage)
                        }
                    }
                }

                DisclosureGroup("Color Presets", isExpanded: $showColorPresetsSection) {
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
                        .help(TooltipStrings.ColorPresets.picker)
                        .disabled(!viewModel.hasSelectedPage)

                        HStack(spacing: 8) {
                            Circle()
                                .fill(viewModel.selectedColorPreset.backgroundColor)
                                .frame(width: 12, height: 12)
                            Circle()
                                .fill(viewModel.selectedColorPreset.gradientSecondColor ?? viewModel.selectedColorPreset.backgroundColor)
                                .frame(width: 12, height: 12)
                            Circle()
                                .fill(viewModel.selectedColorPreset.titleColor)
                                .frame(width: 12, height: 12)
                            Circle()
                                .fill(viewModel.selectedColorPreset.subtitleColor)
                                .frame(width: 12, height: 12)
                            Text(viewModel.selectedColorPreset.recommendedFor)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Button("Apply Color Preset") {
                            viewModel.applyColorPreset(viewModel.selectedColorPreset)
                        }
                        .help(TooltipStrings.ColorPresets.apply)
                        .disabled(!viewModel.hasSelectedPage)
                    }
                    .help(TooltipStrings.ColorPresets.section)
                }

                DisclosureGroup("Template Style", isExpanded: $showTemplateSection) {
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
                        .help(TooltipStrings.Templates.picker)
                        .disabled(!viewModel.hasSelectedPage)

                        Button("Apply Template") {
                            viewModel.applyTemplate(viewModel.selectedTemplate)
                        }
                        .help(TooltipStrings.Templates.apply)
                        .disabled(!viewModel.hasSelectedPage)
                    }
                }

                DisclosureGroup("Typography", isExpanded: $showTypographySection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        DisclosureGroup("Title") {
                            VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                                Picker("Font", selection: viewModel.titleFontNameBinding) {
                                    ForEach(viewModel.availableFontNames, id: \.self) { fontName in
                                        Text(fontName).tag(fontName)
                                    }
                                }
                                .pickerStyle(.menu)
                                .help(TooltipStrings.Typography.titleFont)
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
                                    .help(TooltipStrings.Typography.titleColor)
                                    .disabled(!viewModel.hasSelectedPage)

                                Picker("Weight", selection: viewModel.titleWeightBinding) {
                                    ForEach(viewModel.availableFontWeights, id: \.self) { weight in
                                        Text(weight.displayName).tag(weight)
                                    }
                                }
                                .pickerStyle(.menu)
                                .help(TooltipStrings.Typography.titleWeight)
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
                        }

                        DisclosureGroup("Subtitle") {
                            VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                                Picker("Font", selection: viewModel.subtitleFontNameBinding) {
                                    ForEach(viewModel.availableFontNames, id: \.self) { fontName in
                                        Text(fontName).tag(fontName)
                                    }
                                }
                                .pickerStyle(.menu)
                                .help(TooltipStrings.Typography.subtitleFont)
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
                                    .help(TooltipStrings.Typography.subtitleColor)
                                    .disabled(!viewModel.hasSelectedPage)

                                Picker("Weight", selection: viewModel.subtitleWeightBinding) {
                                    ForEach(viewModel.availableFontWeights, id: \.self) { weight in
                                        Text(weight.displayName).tag(weight)
                                    }
                                }
                                .pickerStyle(.menu)
                                .help(TooltipStrings.Typography.subtitleWeight)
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
                        }
                    }
                    .help(TooltipStrings.Typography.section)
                }

                DisclosureGroup("Device Frame", isExpanded: $showDeviceFrameSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        Toggle("Enable frame", isOn: viewModel.frameEnabledBinding)
                            .help(TooltipStrings.DeviceFrame.enable)
                            .disabled(!viewModel.hasSelectedPage)

                        Toggle("Auto match official frame", isOn: viewModel.autoMatchFrameEnabledBinding)
                            .help(TooltipStrings.DeviceFrame.autoMatch)
                            .disabled(!viewModel.hasSelectedPage || !viewModel.frameEnabledBinding.wrappedValue)

                        Picker("Manual override", selection: viewModel.frameStyleIDBinding) {
                            ForEach(viewModel.availableFrameStyles) { frameStyle in
                                Text(frameStyle.displayName).tag(frameStyle.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .help(TooltipStrings.DeviceFrame.style)
                        .disabled(
                            !viewModel.hasSelectedPage ||
                            !viewModel.frameEnabledBinding.wrappedValue ||
                            viewModel.autoMatchFrameEnabledBinding.wrappedValue
                        )

                        if viewModel.frameEnabledBinding.wrappedValue && viewModel.autoMatchFrameEnabledBinding.wrappedValue {
                            Text("Resolved frame: \(viewModel.effectiveFrameStyle.displayName)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .accessibilityLabel("Resolved frame \(viewModel.effectiveFrameStyle.displayName)")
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
                            .help(TooltipStrings.DeviceFrame.shadow)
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
                    .help(TooltipStrings.DeviceFrame.section)
                }

                GroupBox("Image placement") {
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
                    }
                }

                DisclosureGroup("Export", isExpanded: $showExportSection) {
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
                        .help(TooltipStrings.Export.exportAllSets)
                        .disabled(!viewModel.canExportAllSets)

                        Button("Save Project") {
                            viewModel.saveProject()
                        }

                        Button("Save Project As") {
                            viewModel.saveProjectAs()
                        }

                        Button("Open Project") {
                            viewModel.openProject()
                        }

                        Button("New Project") {
                            viewModel.newProject()
                        }

                        if let currentURL = viewModel.currentProjectURL {
                            Text("Current: \(currentURL.lastPathComponent)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Current: Unsaved project")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        if viewModel.hasUnsavedChanges {
                            Text("Unsaved changes")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.orange)
                        } else if let lastSaved = viewModel.lastSavedDate {
                            Text("Saved: \(lastSaved.formatted(date: .omitted, time: .shortened))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                DisclosureGroup("Pre-Export Checklist", isExpanded: $showChecklistSection) {
                    VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
                        HStack(spacing: 8) {
                            Text("Errors: \(errorCount(in: viewModel.validationIssuesForProject))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.red)
                            Text("Warnings: \(warningCount(in: viewModel.validationIssuesForProject))")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.orange)
                        }

                        Button("Run Checklist") {
                            viewModel.runValidation()
                        }
                        .help(TooltipStrings.Checklist.run)

                        if viewModel.validationIssuesForProject.isEmpty {
                            Text("No validation issues.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(viewModel.validationIssuesForProject.prefix(12)) { issue in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(severityLabel(issue.severity)) \(issue.message)")
                                        .font(.caption)
                                    if let suggestion = issue.suggestedFix, !suggestion.isEmpty {
                                        Text("Fix: \(suggestion)")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(6)
                                .background(.thinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                    .padding(.top, 8)
                    .help(TooltipStrings.Checklist.section)
                }

                if !viewModel.statusMessage.isEmpty {
                    Text(viewModel.statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.top, 4)
                }
            }
            .padding(UIConstants.panelPadding)
        }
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
