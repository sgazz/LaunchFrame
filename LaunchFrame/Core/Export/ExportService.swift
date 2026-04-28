import SwiftUI
import AppKit
import AVFoundation
import QuartzCore

final class ExportService {
    @MainActor
    func exportPNG(page: ScreenshotPage, image: NSImage?, to url: URL) throws {
        let canvasSize = try validateCanvasSize(page.devicePreset.size)
        if page.contentMode == .screenshot && image == nil {
            throw ExportError.missingScreenshotData
        }
        try ensureOutputURLWritable(url)

        let exportView = ExportCompositionView(page: page, image: image)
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

        do {
            try pngData.write(to: url, options: .atomic)
        } catch {
            throw ExportError.fileWriteFailed
        }
    }

    func validateCanvasSize(_ size: CGSize) throws -> CGSize {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 else {
            throw ExportError.invalidDeviceDimensions
        }
        return size
    }

    private func ensureOutputURLWritable(_ url: URL) throws {
        guard url.isFileURL else { throw ExportError.outputNotWritable }
        let parent = url.deletingLastPathComponent()
        do {
            try FileAccessHelper.withSecurityScopedAccess(parent) {
                try FileAccessHelper.verifyWritableDirectoryByTempFile(parent)
            }
        } catch {
            throw ExportError.outputNotWritable
        }
    }

    func exportAppPreviewVideo(
        page: ScreenshotPage,
        sourceVideoURL: URL,
        to outputURL: URL,
        startTimeSeconds: Double,
        endTimeSeconds: Double?,
        muteAudio: Bool
    ) async throws {
        let sourceAsset = AVURLAsset(url: sourceVideoURL)
        guard let sourceVideoTrack = try await sourceAsset.loadTracks(withMediaType: .video).first else {
            throw ExportError.videoTrackMissing
        }

        let duration = try await sourceAsset.load(.duration).seconds
        guard duration.isFinite, duration > 0 else {
            throw ExportError.invalidVideoDuration
        }

        let start = max(startTimeSeconds, 0)
        let end = min(endTimeSeconds ?? duration, duration)
        guard end > start else {
            throw ExportError.invalidTrimRange
        }

        let composition = AVMutableComposition()
        guard let compositionVideoTrack = composition.addMutableTrack(
            withMediaType: .video,
            preferredTrackID: kCMPersistentTrackID_Invalid
        ) else {
            throw ExportError.renderFailed
        }

        let trimRange = CMTimeRange(
            start: CMTime(seconds: start, preferredTimescale: 600),
            end: CMTime(seconds: end, preferredTimescale: 600)
        )
        try compositionVideoTrack.insertTimeRange(trimRange, of: sourceVideoTrack, at: .zero)
        compositionVideoTrack.preferredTransform = try await sourceVideoTrack.load(.preferredTransform)

        if !muteAudio,
           let sourceAudioTrack = try await sourceAsset.loadTracks(withMediaType: .audio).first,
           let compositionAudioTrack = composition.addMutableTrack(
               withMediaType: .audio,
               preferredTrackID: kCMPersistentTrackID_Invalid
           ) {
            try compositionAudioTrack.insertTimeRange(trimRange, of: sourceAudioTrack, at: .zero)
        }

        let renderSize = page.devicePreset.size
        let resolvedFrameStyle = resolveExportFrameStyle(for: page)
        let videoLayout = makeVideoLayoutRect(renderSize: renderSize, page: page)

        let videoComposition = try await buildVideoComposition(
            page: page,
            sourceVideoTrack: sourceVideoTrack,
            compositionVideoTrack: compositionVideoTrack,
            renderSize: renderSize,
            targetVideoRect: videoLayout,
            resolvedFrameStyle: resolvedFrameStyle
        )

        try? FileManager.default.removeItem(at: outputURL)
        guard let exportSession = AVAssetExportSession(
            asset: composition,
            presetName: AVAssetExportPresetHighestQuality
        ) else {
            throw ExportError.renderFailed
        }

        exportSession.outputURL = outputURL
        exportSession.outputFileType = .mov
        exportSession.videoComposition = videoComposition
        exportSession.shouldOptimizeForNetworkUse = true

        try await exportSession.export(to: outputURL, as: .mov)
    }

    private func makeVideoLayoutRect(renderSize: CGSize, page: ScreenshotPage) -> CGRect {
        let horizontalInset: CGFloat = 100
        let bottomInset: CGFloat = 88
        let topReservedForText: CGFloat = 330

        let baseRect = CGRect(
            x: horizontalInset,
            y: bottomInset,
            width: max(renderSize.width - (horizontalInset * 2), 80),
            height: max(renderSize.height - topReservedForText - bottomInset, 80)
        )

        let scale = CGFloat(page.imageScale * page.frameScale)
        let scaled = CGRect(
            x: baseRect.midX - (baseRect.width * scale / 2),
            y: baseRect.midY - (baseRect.height * scale / 2),
            width: baseRect.width * scale,
            height: baseRect.height * scale
        )

        return scaled.offsetBy(dx: page.imageOffsetX, dy: page.imageOffsetY)
    }

    private func buildOverlayLayer(
        page: ScreenshotPage,
        renderSize: CGSize,
        videoRect: CGRect,
        resolvedFrameStyle: DeviceFrameStyle
    ) -> CALayer {
        let overlayLayer = CALayer()
        overlayLayer.frame = CGRect(origin: .zero, size: renderSize)

        let titleLayer = makeTextLayer(
            text: page.titleText,
            fontName: page.titleFontName,
            fontSize: page.titleFontSize,
            fontWeight: page.titleWeight,
            textColor: page.titleColor.nsColor,
            frame: CGRect(x: 80, y: renderSize.height - 180 + page.titleYOffset, width: renderSize.width - 160, height: 88)
        )
        titleLayer.alignmentMode = .center
        overlayLayer.addSublayer(titleLayer)

        let subtitleLayer = makeTextLayer(
            text: page.subtitleText,
            fontName: page.subtitleFontName,
            fontSize: page.subtitleFontSize,
            fontWeight: page.subtitleWeight,
            textColor: page.subtitleColor.nsColor,
            frame: CGRect(x: 80, y: renderSize.height - 250 + page.subtitleYOffset, width: renderSize.width - 160, height: 68)
        )
        subtitleLayer.alignmentMode = .center
        overlayLayer.addSublayer(subtitleLayer)

        if page.frameEnabled && !resolvedFrameStyle.isNone {
            if resolvedFrameStyle.isGeneric {
                overlayLayer.addSublayer(
                    makeGenericFrameLayer(
                        style: resolvedFrameStyle,
                        page: page,
                        videoRect: videoRect
                    )
                )
            } else if let assetName = resolvedFrameStyle.assetName,
                      let officialFrame = NSImage(named: assetName) {
                let officialLayer = CALayer()
                let padding: CGFloat = resolvedFrameStyle.deviceFamily == .iPad ? 20 : 14
                officialLayer.frame = videoRect.insetBy(dx: -padding, dy: -padding)
                officialLayer.contents = officialFrame
                officialLayer.contentsGravity = .resizeAspect
                officialLayer.shadowOpacity = page.frameShadowEnabled ? 0.25 : 0
                officialLayer.shadowRadius = page.frameShadowEnabled ? 10 : 0
                officialLayer.shadowOffset = CGSize(width: 0, height: 4)
                overlayLayer.addSublayer(officialLayer)
            }
        }

        return overlayLayer
    }

    private func buildVideoComposition(
        page: ScreenshotPage,
        sourceVideoTrack: AVAssetTrack,
        compositionVideoTrack: AVCompositionTrack,
        renderSize: CGSize,
        targetVideoRect: CGRect,
        resolvedFrameStyle: DeviceFrameStyle
    ) async throws -> AVVideoComposition {
        let sourceNaturalSize = try await sourceVideoTrack.load(.naturalSize)
        let preferredTransform = try await sourceVideoTrack.load(.preferredTransform)
        let transformedRect = CGRect(origin: .zero, size: sourceNaturalSize).applying(preferredTransform)
        let transformedSize = CGSize(width: abs(transformedRect.width), height: abs(transformedRect.height))

        let scale = min(
            targetVideoRect.width / max(transformedSize.width, 1),
            targetVideoRect.height / max(transformedSize.height, 1)
        )
        let base = preferredTransform.concatenating(CGAffineTransform(scaleX: scale, y: scale))
        let scaledRect = CGRect(origin: .zero, size: sourceNaturalSize).applying(base)
        let transform = base.concatenating(
            CGAffineTransform(
                translationX: targetVideoRect.midX - scaledRect.midX,
                y: targetVideoRect.midY - scaledRect.midY
            )
        )

        var layerInstructionConfig = AVVideoCompositionLayerInstruction.Configuration(trackID: compositionVideoTrack.trackID)
        layerInstructionConfig.setTransform(transform, at: .zero)
        let layerInstruction = AVVideoCompositionLayerInstruction(configuration: layerInstructionConfig)

        let instructionConfig = AVVideoCompositionInstruction.Configuration(
            backgroundColor: nil,
            enablePostProcessing: true,
            layerInstructions: [layerInstruction],
            requiredSourceSampleDataTrackIDs: [],
            timeRange: CMTimeRange(start: .zero, duration: compositionVideoTrack.timeRange.duration)
        )
        let instruction = AVVideoCompositionInstruction(configuration: instructionConfig)

        let parentLayer = CALayer()
        parentLayer.frame = CGRect(origin: .zero, size: renderSize)

        let backgroundLayer = makeBackgroundLayer(page: page, frame: parentLayer.frame)
        parentLayer.addSublayer(backgroundLayer)

        let videoLayer = CALayer()
        videoLayer.frame = parentLayer.frame
        parentLayer.addSublayer(videoLayer)

        let overlayLayer = buildOverlayLayer(
            page: page,
            renderSize: renderSize,
            videoRect: targetVideoRect,
            resolvedFrameStyle: resolvedFrameStyle
        )
        parentLayer.addSublayer(overlayLayer)

        let animationTool = AVVideoCompositionCoreAnimationTool(
            postProcessingAsVideoLayer: videoLayer,
            in: parentLayer
        )
        let videoConfig = AVVideoComposition.Configuration(
            animationTool: animationTool,
            colorPrimaries: nil,
            colorTransferFunction: nil,
            colorYCbCrMatrix: nil,
            customVideoCompositorClass: nil,
            frameDuration: CMTime(value: 1, timescale: 30),
            instructions: [instruction],
            outputBufferDescription: [],
            renderScale: 1.0,
            renderSize: renderSize,
            sourceSampleDataTrackIDs: [],
            sourceTrackIDForFrameTiming: compositionVideoTrack.trackID,
            spatialVideoConfigurations: []
        )
        return AVVideoComposition(configuration: videoConfig)
    }

    private func makeBackgroundLayer(page: ScreenshotPage, frame: CGRect) -> CALayer {
        if page.useGradientBackground {
            let gradient = CAGradientLayer()
            gradient.frame = frame
            gradient.colors = [
                page.backgroundColor.nsColor.cgColor,
                (page.gradientSecondColor?.nsColor ?? page.backgroundColor.nsColor.withAlphaComponent(0.6)).cgColor
            ]
            gradient.startPoint = page.gradientDirection.coreAnimationStartPoint
            gradient.endPoint = page.gradientDirection.coreAnimationEndPoint
            return gradient
        }

        let solid = CALayer()
        solid.frame = frame
        solid.backgroundColor = page.backgroundColor.nsColor.cgColor
        return solid
    }

    private func makeTextLayer(
        text: String,
        fontName: String,
        fontSize: Double,
        fontWeight: TemplateFontWeight,
        textColor: NSColor,
        frame: CGRect
    ) -> CATextLayer {
        let layer = CATextLayer()
        layer.frame = frame
        layer.contentsScale = 2
        layer.isWrapped = true
        layer.truncationMode = .end
        layer.foregroundColor = textColor.cgColor

        let font = resolvedNSFont(name: fontName, size: fontSize, weight: fontWeight)
        layer.font = font
        layer.fontSize = font.pointSize
        layer.string = text
        return layer
    }

    private func resolvedNSFont(name: String, size: Double, weight: TemplateFontWeight) -> NSFont {
        if name != "System", let custom = NSFont(name: name, size: size) {
            return custom
        }
        return NSFont.systemFont(ofSize: size, weight: nsFontWeight(from: weight))
    }

    private func nsFontWeight(from weight: TemplateFontWeight) -> NSFont.Weight {
        switch weight {
        case .ultraLight: return .ultraLight
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        }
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

    private func makeGenericFrameLayer(
        style: DeviceFrameStyle,
        page: ScreenshotPage,
        videoRect: CGRect
    ) -> CALayer {
        let padding: CGFloat = style.deviceFamily == .iPad ? 18 : 14
        let frameRect = videoRect.insetBy(dx: -padding, dy: -padding)
        let radius = CGFloat(page.frameCornerRadius)

        let shape = CAShapeLayer()
        shape.frame = frameRect
        shape.path = CGPath(
            roundedRect: CGRect(origin: .zero, size: frameRect.size),
            cornerWidth: radius,
            cornerHeight: radius,
            transform: nil
        )
        shape.fillColor = genericFillColor(for: style).cgColor
        shape.strokeColor = genericStrokeColor(for: style).cgColor
        shape.lineWidth = style.deviceFamily == .iPad ? 20 : 16
        shape.shadowOpacity = page.frameShadowEnabled ? 0.25 : 0
        shape.shadowRadius = page.frameShadowEnabled ? 10 : 0
        shape.shadowOffset = CGSize(width: 0, height: 4)
        return shape
    }

    private func genericFillColor(for style: DeviceFrameStyle) -> NSColor {
        switch style.id {
        case "generic-iphone-light", "generic-ipad-light":
            return NSColor.white.withAlphaComponent(0.95)
        default:
            return NSColor.black.withAlphaComponent(0.92)
        }
    }

    private func genericStrokeColor(for style: DeviceFrameStyle) -> NSColor {
        switch style.id {
        case "generic-iphone-light", "generic-ipad-light":
            return NSColor.black.withAlphaComponent(0.15)
        default:
            return NSColor.white.withAlphaComponent(0.12)
        }
    }
}

enum ExportError: Error, LocalizedError, Equatable {
    case renderFailed
    case videoTrackMissing
    case invalidTrimRange
    case invalidVideoDuration
    case exportCancelled
    case invalidDeviceDimensions
    case missingScreenshotData
    case outputNotWritable
    case fileWriteFailed

    var errorDescription: String? {
        switch self {
        case .renderFailed:
            return "Export nije uspeo. Proveri podatke projekta i pokušaj ponovo."
        case .videoTrackMissing:
            return "Video fajl nema validan video track."
        case .invalidTrimRange:
            return "Start i end vreme za video nisu validni."
        case .invalidVideoDuration:
            return "Video trajanje nije validno."
        case .exportCancelled:
            return "Video export je otkazan."
        case .invalidDeviceDimensions:
            return "Export failed: invalid device dimensions"
        case .missingScreenshotData:
            return "Export failed: missing screenshot image"
        case .outputNotWritable:
            return "Export failed: output path is not writable"
        case .fileWriteFailed:
            return "Export failed: could not write file"
        }
    }
}

private struct ExportCompositionView: View {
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
                    startPoint: page.gradientDirection.swiftUIStartPoint,
                    endPoint: page.gradientDirection.swiftUIEndPoint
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
