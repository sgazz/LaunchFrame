import SwiftUI

struct AboutLaunchFrameView: View {
    @Environment(\.dismiss) private var dismiss

    private var appVersionLabel: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "v\(version) (\(build))"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LaunchFrame")
                .font(.title2.bold())

            Text("Internal macOS tool for preparing App Store screenshots quickly and consistently.")
                .font(.body)

            Text(appVersionLabel)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Internal tool note: this app is for private production workflow use.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()
                Button("Close") { dismiss() }
            }
        }
        .padding(20)
        .frame(width: 460)
    }
}
