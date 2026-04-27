import SwiftUI

struct GettingStartedView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Getting Started")
                .font(.title3.bold())

            Group {
                Text("1. Import screenshot")
                Text("2. Choose device preset")
                Text("3. Add title and subtitle")
                Text("4. Apply template and color preset")
                Text("5. Export selected page or full set")
            }
            .font(.body)

            Text("Tip: Use App Profiles and Text Presets to speed up daily screenshot setup.")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()
                Button("Close") { dismiss() }
            }
        }
        .padding(20)
        .frame(width: 420)
    }
}
