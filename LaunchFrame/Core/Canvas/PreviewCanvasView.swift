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
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.black.opacity(0.06))
                        .padding(10)

                    ScrollView([.horizontal, .vertical]) {
                        compositionBody
                            .frame(width: canvasWidth, height: canvasHeight)
                            .clipShape(RoundedRectangle(cornerRadius: UIConstants.canvasCornerRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: UIConstants.canvasCornerRadius)
                                    .stroke(.white.opacity(0.35), lineWidth: 1)
                            )
                            .shadow(color: .black.opacity(0.18), radius: UIConstants.canvasShadowRadius + 2, y: 6)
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
    }

    private var previewToolbar: some View {
        HStack(spacing: 10) {
            Picker("Preview size", selection: $previewSizeMode) {
                ForEach(PreviewSizeMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 220)
            .help(TooltipStrings.Preview.sizePicker)

            Divider().frame(height: 20)

            Button("Fit Width") { viewModel.fitImageToWidth() }
                .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
            Button("Fit Height") { viewModel.fitImageToHeight() }
                .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
            Button("Center") { viewModel.centerImage() }
                .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)
            Button("Reset Image") { viewModel.resetImageTransform() }
                .disabled(viewModel.selectedPage?.contentMode != .screenshot || viewModel.importedImage == nil)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(viewModel.selectedSetName) · \(viewModel.selectedPageName)")
                    .font(.caption.weight(.semibold))
                Text(viewModel.selectedPreset.resolutionLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.regularMaterial)
        .overlay(alignment: .bottom) {
            Divider()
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
}
