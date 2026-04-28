import SwiftUI
import AppKit
import AVKit

private enum PreviewSizeMode: String, CaseIterable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }

    var multiplier: CGFloat {
        switch self {
        case .small: return 0.8
        case .medium: return 1.0
        case .large: return 1.2
        }
    }
}

struct PreviewCanvasView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    @Binding var showInspector: Bool
    @State private var isDropTargeted = false
    @State private var previewSizeMode: PreviewSizeMode = .medium

    private let previewPadding: CGFloat = 28

    var body: some View {
        VStack(spacing: 0) {
            previewToolbar

            GeometryReader { proxy in
                let presetSize = viewModel.selectedPreset.size
                let baseScale = basePreviewScale(for: viewModel.selectedPreset)
                let scaledPreview = safeScale(baseScale * previewSizeMode.multiplier)
                let canvasWidth = safeDimension(presetSize.width * scaledPreview)
                let canvasHeight = safeDimension(presetSize.height * scaledPreview)

                ZStack {
                    workspaceBackground
                        .padding(10)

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
                                minWidth: max(proxy.size.width - previewPadding * 2, 1),
                                minHeight: max(proxy.size.height - previewPadding * 2, 1),
                                alignment: .center
                            )
                            .padding(previewPadding)
                            .help(TooltipStrings.Preview.canvas)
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
                            .foregroundStyle(.white)
                            .padding(previewPadding)
                    }
                }
            }
        }
        .background(AppTheme.appBackground)
    }

    private var previewToolbar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "viewfinder")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppTheme.sectionWorkspace)
                    Text("Preview")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(AppTheme.primaryText)
                }

                Picker("Preview size", selection: $previewSizeMode) {
                    ForEach(PreviewSizeMode.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 220)
                .help(TooltipStrings.Preview.sizePicker)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.panelBackgroundElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )

            Menu {
                Button("Apply Random Text Preset") { viewModel.applyRandomTextPresetQuickAction() }
                    .disabled(!viewModel.hasSelectedPage || viewModel.filteredTextPresets.isEmpty)
                Button("Apply Selected Template") { viewModel.applySelectedTemplateQuickAction() }
                    .disabled(!viewModel.hasSelectedPage)
                Button("Apply Selected Color Preset") { viewModel.applySelectedColorPresetQuickAction() }
                    .disabled(!viewModel.hasSelectedPage)
                Divider()
                Button("Center Image") { viewModel.centerImage() }
                    .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                Button("Fit Image Width") { viewModel.fitImageToWidth() }
                    .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                Button("Fit Image Height") { viewModel.fitImageToHeight() }
                    .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
                Button("Reset Image Transform") { viewModel.resetImageTransform() }
                    .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
            } label: {
                Label("Quick Actions", systemImage: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
            }
            .menuStyle(.borderlessButton)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppTheme.panelBackgroundElevated)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )
            .help("Run fast workflow actions")

            Spacer(minLength: 10)

            HStack(spacing: 10) {
                Button(showInspector ? "Hide Inspector" : "Show Inspector") {
                    showInspector.toggle()
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accentSoft)
                .help("Toggle the right-side inspector panel")

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(viewModel.selectedSetName) · \(viewModel.selectedPageName)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text(viewModel.selectedPreset.resolutionLabel)
                        .font(.caption2)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(
            ZStack {
                AppTheme.panelBackground
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.04),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AppTheme.panelBorder)
                .frame(height: 1)
        }
    }

    @ViewBuilder
    private var compositionBody: some View {
        if viewModel.selectedSet == nil {
            ContentUnavailableView(
                "No selected set",
                systemImage: "square.stack.3d.up.slash",
                description: Text("Create or select a screenshot set to start editing.")
            )
        } else if viewModel.selectedPage == nil {
            ContentUnavailableView(
                "No selected page",
                systemImage: "rectangle.on.rectangle.slash",
                description: Text("Add or select a page in the current set.")
            )
        } else {
            let page = viewModel.selectedPage

            ZStack {
                if page?.useGradientBackground == true {
                    LinearGradient(
                        colors: [
                            (page?.backgroundColor.swiftUIColor ?? .blue),
                            (page?.gradientSecondColor?.swiftUIColor ?? (page?.backgroundColor.swiftUIColor ?? .blue).opacity(0.6))
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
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
                .foregroundStyle(.white)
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
            .foregroundStyle(.white)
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

    private func basePreviewScale(for preset: DevicePreset) -> CGFloat {
        let isIPadLandscape = preset.familyName == "iPad" && preset.size.width > preset.size.height
        if isIPadLandscape { return 0.18 }

        switch preset.familyName {
        case "iPhone":
            return 0.22
        case "iPad":
            return 0.16
        default:
            return 0.20
        }
    }

    private var workspaceBackground: some View {
        RoundedRectangle(cornerRadius: 16)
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
                    .clipShape(RoundedRectangle(cornerRadius: 16))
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
                .clipShape(RoundedRectangle(cornerRadius: 16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.panelBorder, lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.1), radius: 14, y: 8)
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
