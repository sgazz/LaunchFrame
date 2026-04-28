import SwiftUI
import AppKit
import AVKit

private enum PreviewSizeMode: String, CaseIterable, Identifiable {
    case small
    case medium
    case large
    case fit
    case actual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        case .fit: return "Fit"
        case .actual: return "Actual Size"
        }
    }
}

struct PreviewCanvasView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    @Binding var showInspector: Bool
    @State private var isDropTargeted = false
    @State private var previewSizeMode: PreviewSizeMode = .medium
    @State private var hasDismissedWelcome = false
    @State private var welcomeProjectName: String = "Untitled Project"
    @State private var welcomeDevicePreset: DevicePreset = .iphone69Portrait
    @State private var welcomeContentMode: PageContentMode = .screenshot

    private let previewPadding: CGFloat = 28
    private let toolbarOuterPadding: CGFloat = UIConstants.panelCompactPadding

    var body: some View {
        VStack(spacing: 0) {
            previewToolbar

            GeometryReader { proxy in
                let presetSize = viewModel.selectedPreset.size
                let fitScale = fittedPreviewScale(for: viewModel.selectedPreset, availableSize: proxy.size)
                let scaledPreview = safeScale(previewScale(for: viewModel.selectedPreset, fitScale: fitScale))
                let canvasWidth = safeDimension(presetSize.width * scaledPreview)
                let canvasHeight = safeDimension(presetSize.height * scaledPreview)

                ZStack {
                    workspaceBackground
                        .padding(UIConstants.panelCompactPadding)

                    if shouldShowWorkspaceWelcome {
                        workspaceWelcomeState
                            .frame(
                                maxWidth: min(max(proxy.size.width - 80, 620), 900),
                                maxHeight: .infinity,
                                alignment: .center
                            )
                            .padding(.horizontal, 28)
                            .padding(.vertical, 24)
                    } else {
                        ScrollView([.horizontal, .vertical]) {
                            compositionBody
                                .frame(width: canvasWidth, height: canvasHeight)
                                .clipShape(RoundedRectangle(cornerRadius: UIConstants.canvasCornerRadius))
                                .overlay(
                                    RoundedRectangle(cornerRadius: UIConstants.canvasCornerRadius)
                                        .stroke(AppTheme.panelBorder, lineWidth: 1)
                                )
                                .shadow(color: .black.opacity(0.26), radius: UIConstants.canvasShadowRadius + 10, y: 16)
                                .shadow(color: .white.opacity(0.08), radius: 12, y: -2)
                                .frame(
                                    minWidth: max(proxy.size.width - previewPadding * 2.4, 1),
                                    minHeight: max(proxy.size.height - previewPadding * 2.2, 1),
                                    alignment: .center
                                )
                                .padding(previewPadding + 4)
                                .help(TooltipStrings.Preview.canvas)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onDrop(of: viewModel.dropTypes, isTargeted: $isDropTargeted) { providers in
                    viewModel.handleDrop(providers: providers)
                }
                .help(TooltipStrings.Preview.dropTarget)
                .overlay {
                    if isDropTargeted {
                        RoundedRectangle(cornerRadius: UIConstants.canvasCornerRadius)
                            .stroke(style: StrokeStyle(lineWidth: 3, dash: [10]))
                            .foregroundStyle(AppTheme.accent)
                            .padding(previewPadding)
                    }
                }
            }
        }
        .background(AppTheme.appBackground)
        .onAppear {
            hasDismissedWelcome = false
        }
        .onChange(of: viewModel.lastModifiedDate) { _, _ in
            if viewModel.lastModifiedDate != nil {
                hasDismissedWelcome = true
            }
        }
    }

    private var previewToolbar: some View {
        HStack(spacing: 14) {
            // LEFT ZONE
            Text(currentProjectName)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(AppTheme.primaryText)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: 260, alignment: .leading)

            Divider()
                .frame(height: 22)
                .overlay(AppTheme.cardBorder)

            // CENTER ZONE
            HStack(spacing: 10) {
                Menu {
                    ForEach(PreviewSizeMode.allCases) { mode in
                        Button {
                            previewSizeMode = mode
                        } label: {
                            HStack {
                                Text(mode.title)
                                if previewSizeMode == mode {
                                    Spacer()
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    Label("Preview Size", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: UIConstants.iconSizeMedium, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .menuStyle(.borderlessButton)
                .help(TooltipStrings.Preview.sizePicker)

                Menu {
                    Button("Center Image") { viewModel.centerImage() }
                        .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                    Button("Fit Image Width") { viewModel.fitImageToWidth() }
                        .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                    Button("Fit Image Height") { viewModel.fitImageToHeight() }
                        .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                    Button("Reset Image Transform") { viewModel.resetImageTransform() }
                        .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                } label: {
                    Label("Canvas", systemImage: "wand.and.stars")
                        .font(.system(size: UIConstants.iconSizeMedium, weight: .semibold))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
                .menuStyle(.borderlessButton)
                .help("Run direct canvas workflow actions")
            }

            Spacer(minLength: 12)

            // RIGHT ZONE
            HStack(spacing: 8) {
                Button {
                    showInspector.toggle()
                } label: {
                    Image(systemName: "sidebar.right")
                        .font(.system(size: UIConstants.iconSizeMedium, weight: .semibold))
                        .frame(width: 18, height: 18)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help("Toggle the right-side inspector panel")
            }
        }
        .padding(.horizontal, toolbarOuterPadding)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius)
                .fill(AppTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
        .padding(.horizontal, UIConstants.panelCompactPadding)
        .padding(.top, UIConstants.panelCompactPadding)
        .padding(.bottom, 8)
        .shadow(color: .black.opacity(UIConstants.shadowOpacityMedium), radius: UIConstants.shadowRadiusSoft, x: 0, y: 4)
    }

    private var currentProjectName: String {
        let namedSet = viewModel.selectedSet?.name.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !namedSet.isEmpty {
            return namedSet
        }
        return viewModel.currentProjectURL?.lastPathComponent ?? "Untitled Project"
    }

    @ViewBuilder
    private var compositionBody: some View {
        let page = viewModel.selectedPage

        ZStack {
            if page?.useGradientBackground == true {
                LinearGradient(
                    colors: [
                        (page?.backgroundColor.swiftUIColor ?? .blue),
                        (page?.gradientSecondColor?.swiftUIColor ?? (page?.backgroundColor.swiftUIColor ?? .blue).opacity(0.6))
                    ],
                    startPoint: page?.gradientDirection.swiftUIStartPoint ?? .topLeading,
                    endPoint: page?.gradientDirection.swiftUIEndPoint ?? .bottomTrailing
                )
            } else {
                page?.backgroundColor.swiftUIColor ?? .blue
            }

            VStack(spacing: 10) {
                Text(viewModel.activeLocalizedTitleText)
                    .font(
                        resolvedFont(
                            name: page?.titleFontName ?? "System",
                            size: page?.titleFontSize ?? TemplateStyle.defaultStyle.titleFontSize,
                            weight: page?.titleWeight ?? .bold
                        )
                    )
                    .multilineTextAlignment(.center)
                    .foregroundStyle(page?.titleColor.swiftUIColor ?? .white)
                    .lineLimit(2)
                    .padding(.top, 26)
                    .padding(.horizontal, 24)
                    .offset(y: page?.titleYOffset ?? 0)

                Text(viewModel.activeLocalizedSubtitleText)
                    .font(
                        resolvedFont(
                            name: page?.subtitleFontName ?? "System",
                            size: page?.subtitleFontSize ?? TemplateStyle.defaultStyle.subtitleFontSize,
                            weight: page?.subtitleWeight ?? .medium
                        )
                    )
                    .multilineTextAlignment(.center)
                    .foregroundStyle(page?.subtitleColor.swiftUIColor ?? .white.opacity(0.95))
                    .lineLimit(2)
                    .padding(.horizontal, 24)
                    .offset(y: page?.subtitleYOffset ?? 0)

                Spacer(minLength: 10)

                mediaContentView
            }
        }
    }

    @ViewBuilder
    private var mediaContentView: some View {
        if viewModel.selectedPage?.contentMode == .video {
            if let player = viewModel.activeVideoPlayer, viewModel.hasSelectedVideoFile {
                let pageForFrame = viewModel.selectedPage ?? ScreenshotPage.makeDefault(index: 1)
                ZStack {
                    VideoPlayer(player: player)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    DeviceFrameLayerView(page: pageForFrame, resolvedStyle: viewModel.effectiveFrameStyle)
                }
                .scaleEffect(CGFloat((viewModel.selectedPage?.imageScale ?? 1) * (viewModel.selectedPage?.frameScale ?? 1)))
                .offset(
                    x: CGFloat(viewModel.selectedPage?.imageOffsetX ?? 0),
                    y: CGFloat(viewModel.selectedPage?.imageOffsetY ?? 0)
                )
                .padding(.horizontal, 32)
                .padding(.bottom, 28)
            } else {
                ContentUnavailableView(
                    "No video imported",
                    systemImage: "film.badge.plus",
                    description: Text("Import a .mov or .mp4 file from the Video section.")
                )
                .foregroundStyle(AppTheme.primaryText)
                .padding(.bottom, 30)
            }
        } else if let image = viewModel.importedImage {
            let pageForFrame = viewModel.selectedPage ?? ScreenshotPage.makeDefault(index: 1)
            ZStack {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFit()

                DeviceFrameLayerView(page: pageForFrame, resolvedStyle: viewModel.effectiveFrameStyle)
            }
            .scaleEffect(CGFloat((viewModel.selectedPage?.imageScale ?? 1) * (viewModel.selectedPage?.frameScale ?? 1)))
            .offset(
                x: CGFloat(viewModel.selectedPage?.imageOffsetX ?? 0),
                y: CGFloat(viewModel.selectedPage?.imageOffsetY ?? 0)
            )
            .padding(.horizontal, 32)
            .padding(.bottom, 28)
        } else {
            ContentUnavailableView(
                "No screenshot imported",
                systemImage: "photo.badge.plus",
                description: Text("Drop an image here or use Import Image in the sidebar.")
            )
            .foregroundStyle(AppTheme.primaryText)
            .padding(.bottom, 30)
        }
    }

    private func resolvedFont(name: String, size: Double, weight: TemplateFontWeight) -> Font {
        let isSystem = name == "System" || NSFont(name: name, size: size) == nil
        if isSystem {
            return .system(size: size, weight: weight.swiftUIFontWeight, design: .rounded)
        }
        return .custom(name, size: size).weight(weight.swiftUIFontWeight)
    }

    private func safeDimension(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 1 }
        return max(value, 1)
    }

    private func safeScale(_ value: CGFloat) -> CGFloat {
        guard value.isFinite else { return 0.2 }
        return max(value, 0.01)
    }

    private func fittedPreviewScale(for preset: DevicePreset, availableSize: CGSize) -> CGFloat {
        let horizontalPadding = (previewPadding + 4) * 2.4
        let verticalPadding = (previewPadding + 4) * 2.2
        let usableWidth = max(availableSize.width - horizontalPadding, 1)
        let usableHeight = max(availableSize.height - verticalPadding, 1)
        let widthScale = usableWidth / max(preset.size.width, 1)
        let heightScale = usableHeight / max(preset.size.height, 1)
        let rawFit = min(widthScale, heightScale)
        return safeScale(rawFit * 0.92)
    }

    private func previewScale(for preset: DevicePreset, fitScale: CGFloat) -> CGFloat {
        switch previewSizeMode {
        case .small:
            return fitScale * 0.78
        case .medium:
            return fitScale * 0.92
        case .large:
            return fitScale * 1.08
        case .fit:
            return fitScale
        case .actual:
            // Keep "Actual Size" practical for very large canvases.
            return min(1.0, fitScale * 1.35)
        }
    }

    private var shouldShowWorkspaceWelcome: Bool {
        let isFreshSession = viewModel.currentProjectURL == nil
            && !viewModel.hasUnsavedChanges
            && !hasAnyImportedContent
        if !viewModel.hasSelectedSet || !viewModel.hasSelectedPage {
            return true
        }
        return isFreshSession && !hasDismissedWelcome
    }

    private var hasAnyImportedContent: Bool {
        viewModel.sets.contains { set in
            set.pages.contains { page in
                page.screenshotPNGData != nil || !(page.videoFilePath ?? "").isEmpty
            }
        }
    }

    private var workspaceWelcomeState: some View {
        VStack(spacing: 26) {
            VStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 84, height: 84)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.20), radius: 10, y: 5)

                Text("LaunchFrame")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(AppTheme.primaryText)

                Text("Create App Store screenshots faster.")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 12) {
                Button("Create Project") {
                    createProjectFromWelcome(importImageAfterCreation: false)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.sectionProject)
                .controlSize(.large)

                Button("Create & Import Image") {
                    createProjectFromWelcome(importImageAfterCreation: true)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)

                Button("Open Project") {
                    hasDismissedWelcome = true
                    viewModel.openProject()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Start")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.secondaryText)

                HStack(spacing: 12) {
                    TextField("Project Name", text: $welcomeProjectName)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            createProjectFromWelcome(importImageAfterCreation: false)
                        }

                    Picker("Device Preset", selection: $welcomeDevicePreset) {
                        ForEach(DevicePreset.allCases) { preset in
                            Text(preset.displayName).tag(preset)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(minWidth: 240)

                    Picker("Mode", selection: $welcomeContentMode) {
                        Text("Screenshot").tag(PageContentMode.screenshot)
                        Text("Video").tag(PageContentMode.video)
                    }
                    .pickerStyle(.segmented)
                    .frame(minWidth: 220)
                }
            }
            .frame(maxWidth: 680, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                    .fill(AppTheme.cardBackgroundElevated.opacity(0.95))
            )
            .overlay(
                RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                    .stroke(AppTheme.cardBorder, lineWidth: 1)
            )

            if !viewModel.recentProjectURLs.isEmpty {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(viewModel.recentProjectURLs.prefix(4)), id: \.path) { url in
                            Button {
                                viewModel.openRecentProject(url)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.system(size: UIConstants.iconSizeSmall, weight: .semibold))
                                        .foregroundStyle(AppTheme.sectionWorkspace)
                                    Text(url.lastPathComponent)
                                        .font(.callout)
                                        .foregroundStyle(AppTheme.primaryText)
                                        .lineLimit(1)
                                    Spacer(minLength: 0)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 8)
                } label: {
                    Text("Recent Projects")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: 460, alignment: .leading)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                        .fill(AppTheme.cardBackgroundElevated.opacity(0.95))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: UIConstants.innerCardCornerRadius)
                        .stroke(AppTheme.cardBorder, lineWidth: 1)
                )
            }
        }
        .padding(34)
        .frame(maxWidth: 720)
        .background(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 4)
                .fill(AppTheme.cardBackground.opacity(0.86))
        )
        .overlay(
            RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 4)
                .stroke(AppTheme.cardBorder, lineWidth: 1)
        )
        .shadow(color: .black.opacity(UIConstants.shadowOpacityMedium), radius: UIConstants.shadowRadiusMedium, y: 6)
        .padding(.horizontal, 24)
        .padding(.vertical, 24)
    }

    private var workspaceBackground: some View {
        RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 2)
            .fill(
                LinearGradient(
                    colors: [
                        AppTheme.canvasWorkspaceBackground,
                        AppTheme.appBackground.opacity(0.9)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                DotPatternOverlay()
                    .clipShape(RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 2))
                    .opacity(0.22)
            )
            .overlay(
                RadialGradient(
                    colors: [
                        Color.white.opacity(0.14),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: 12,
                    endRadius: 420
                )
                .blendMode(.screen)
                .clipShape(RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 2))
            )
            .overlay(
                LinearGradient(
                    colors: [
                        .clear,
                        Color.black.opacity(0.18)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 2))
            )
            .overlay(
                RoundedRectangle(cornerRadius: UIConstants.cardCornerRadius + 2)
                    .stroke(AppTheme.cardBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(UIConstants.shadowOpacityStrong), radius: UIConstants.shadowRadiusStrong, y: 8)
    }

    private func createProjectFromWelcome(importImageAfterCreation: Bool) {
        hasDismissedWelcome = true
        let trimmedName = welcomeProjectName.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedName = trimmedName.isEmpty ? "Untitled Project" : trimmedName
        viewModel.newProject(
            named: resolvedName,
            preset: welcomeDevicePreset,
            contentMode: welcomeContentMode
        )
        if importImageAfterCreation {
            viewModel.selectImageFromDisk()
        }
    }
}

private struct DotPatternOverlay: View {
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let spacing: CGFloat = 18
                let dotSize: CGFloat = 1.3
                let color = Color.white.opacity(0.18)

                var x: CGFloat = 0
                while x <= size.width {
                    var y: CGFloat = 0
                    while y <= size.height {
                        let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                        context.fill(Path(ellipseIn: rect), with: .color(color))
                        y += spacing
                    }
                    x += spacing
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .allowsHitTesting(false)
    }
}
