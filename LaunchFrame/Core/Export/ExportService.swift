import SwiftUI
import AppKit

final class ExportService {
    @MainActor
    func exportPNG(page: ScreenshotPage, image: NSImage?, to url: URL) throws {
        let canvasSize = page.devicePreset.size
        let exportView = ExportCanvasView(page: page, image: image)
            .frame(width: canvasSize.width, height: canvasSize.height)

        let renderer = ImageRenderer(content: exportView)
        renderer.scale = 1
        renderer.proposedSize = ProposedViewSize(canvasSize)

        guard let nsImage = renderer.nsImage,
              let tiff = nsImage.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let pngData = rep.representation(using: .png, properties: [:]) else {
            throw ExportError.renderFailed
        }

        try pngData.write(to: url, options: .atomic)
    }
}

enum ExportError: Error, LocalizedError {
    case renderFailed

    var errorDescription: String? {
        "Export nije uspeo. Proveri podatke projekta i pokušaj ponovo."
    }
}

private struct ExportCanvasView: View {
    let page: ScreenshotPage
    let image: NSImage?

    var body: some View {
        ZStack {
            if page.useGradientBackground {
                LinearGradient(
                    colors: [
                        page.backgroundColor.swiftUIColor,
                        page.gradientSecondColor?.swiftUIColor ?? page.backgroundColor.swiftUIColor.opacity(0.6)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                page.backgroundColor.swiftUIColor
            }

            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text(page.titleText)
                        .font(
                            resolvedFont(
                                name: page.titleFontName,
                                size: page.titleFontSize,
                                weight: page.titleWeight
                            )
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(page.titleColor.swiftUIColor)
                        .offset(y: page.titleYOffset)

                    Text(page.subtitleText)
                        .font(
                            resolvedFont(
                                name: page.subtitleFontName,
                                size: page.subtitleFontSize,
                                weight: page.subtitleWeight
                            )
                        )
                        .multilineTextAlignment(.center)
                        .foregroundStyle(page.subtitleColor.swiftUIColor)
                        .offset(y: page.subtitleYOffset)
                }
                .padding(.top, 72)
                .padding(.horizontal, 80)

                Spacer(minLength: 40)

                if let image {
                    ZStack {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFit()

                        DeviceFrameLayerView(
                            page: page,
                            resolvedStyle: resolveExportFrameStyle(for: page)
                        )
                    }
                    .scaleEffect(page.imageScale * page.frameScale)
                    .offset(x: page.imageOffsetX, y: page.imageOffsetY)
                    .padding(.horizontal, 100)
                    .padding(.bottom, 88)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func resolvedFont(name: String, size: Double, weight: TemplateFontWeight) -> Font {
        let isSystem = name == "System" || NSFont(name: name, size: size) == nil
        if isSystem {
            return .system(size: size, weight: weight.swiftUIFontWeight, design: .rounded)
        }
        return .custom(name, size: size).weight(weight.swiftUIFontWeight)
    }

    private func resolveExportFrameStyle(for page: ScreenshotPage) -> DeviceFrameStyle {
        if page.autoMatchFrameEnabled {
            if let official = DeviceFrameStyle.autoMatchedOfficialStyle(for: page.devicePreset),
               official.hasAvailableOfficialAsset() {
                return official
            }
            if page.frameEnabled {
                return DeviceFrameStyle.bestGenericStyle(for: page.devicePreset)
            }
            return .none
        }
        return DeviceFrameStyle.style(for: page.manualFrameStyleID ?? page.frameStyleID)
    }
}
