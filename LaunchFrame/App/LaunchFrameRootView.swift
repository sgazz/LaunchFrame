import SwiftUI

@MainActor
struct LaunchFrameRootView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    @State private var showInspector = true

    var body: some View {
        NavigationSplitView {
            EditorSidebarView(viewModel: viewModel)
        } detail: {
            HStack(spacing: 0) {
                PreviewCanvasView(
                    viewModel: viewModel,
                    showInspector: $showInspector
                )

                if showInspector {
                    Divider()
                    InspectorPanelView(viewModel: viewModel)
                        .frame(minWidth: 260, idealWidth: 300, maxWidth: 340)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: showInspector)
            .background(AppTheme.appBackground)
        }
        .navigationSplitViewStyle(.balanced)
        .navigationTitle(viewModel.windowTitle)
        .background(AppTheme.appBackground)
        .sheet(isPresented: $viewModel.showAboutPanel) {
            AboutLaunchFrameView()
        }
        .sheet(isPresented: $viewModel.showHelpPanel) {
            GettingStartedView()
        }
        .preferredColorScheme(viewModel.appearancePreference.preferredColorScheme)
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
