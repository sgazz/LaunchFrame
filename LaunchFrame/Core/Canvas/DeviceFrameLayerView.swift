import SwiftUI
import AppKit

struct DeviceFrameLayerView: View {
    let page: ScreenshotPage
    let resolvedStyle: DeviceFrameStyle

    private var frameStyle: DeviceFrameStyle { resolvedStyle }

    private var effectiveCornerRadius: CGFloat {
        CGFloat(page.frameCornerRadius)
    }

    private var frameShadow: CGFloat {
        page.frameShadowEnabled ? 10 : 0
    }

    var body: some View {
        if page.frameEnabled && !frameStyle.isNone {
            if frameStyle.isGeneric {
                RoundedRectangle(cornerRadius: effectiveCornerRadius, style: .continuous)
                    .fill(genericFrameFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: effectiveCornerRadius, style: .continuous)
                            .stroke(genericFrameStroke, lineWidth: genericLineWidth)
                    )
                    .padding(genericPadding)
                    .shadow(color: .black.opacity(0.25), radius: frameShadow, y: 4)
                    .allowsHitTesting(false)
            } else if let assetName = frameStyle.assetName, frameStyle.hasAvailableOfficialAsset() {
                Image(assetName)
                    .resizable()
                    .scaledToFit()
                    .padding(officialPadding)
                    .shadow(color: .black.opacity(0.25), radius: frameShadow, y: 4)
                    .allowsHitTesting(false)
            }
        }
    }

    private var genericFrameFill: Color {
        switch frameStyle.id {
        case "generic-iphone-light", "generic-ipad-light":
            return Color.white.opacity(0.95)
        default:
            return Color.black.opacity(0.92)
        }
    }

    private var genericFrameStroke: Color {
        switch frameStyle.id {
        case "generic-iphone-light", "generic-ipad-light":
            return Color.black.opacity(0.15)
        default:
            return Color.white.opacity(0.12)
        }
    }

    private var genericLineWidth: CGFloat {
        switch frameStyle.deviceFamily {
        case .iPad: return 20
        case .iPhone, .generic: return 16
        }
    }

    private var genericPadding: CGFloat {
        switch frameStyle.deviceFamily {
        case .iPad: return 18
        case .iPhone, .generic: return 14
        }
    }

    private var officialPadding: CGFloat {
        switch frameStyle.deviceFamily {
        case .iPad: return 20
        case .iPhone, .generic: return 14
        }
    }
}
