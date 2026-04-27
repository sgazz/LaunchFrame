import SwiftUI

@MainActor
struct LaunchFrameRootView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel

    var body: some View {
        NavigationSplitView {
            EditorSidebarView(viewModel: viewModel)
        } detail: {
            PreviewCanvasView(viewModel: viewModel)
        }
        .navigationSplitViewStyle(.balanced)
        .navigationTitle(viewModel.windowTitle)
        .sheet(isPresented: $viewModel.showAboutPanel) {
            AboutLaunchFrameView()
        }
        .sheet(isPresented: $viewModel.showHelpPanel) {
            GettingStartedView()
        }
    }
}

#Preview {
    LaunchFrameRootView(
        viewModel: LaunchFrameViewModel(
            imageImportService: ImageImportService(),
            exportService: ExportService(),
            projectStorageService: ProjectStorageService()
        )
    )
}
