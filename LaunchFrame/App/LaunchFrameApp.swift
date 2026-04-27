import SwiftUI

@main
@MainActor
struct LaunchFrameApp: App {
    @StateObject private var viewModel = LaunchFrameViewModel(
        imageImportService: ImageImportService(),
        exportService: ExportService(),
        projectStorageService: ProjectStorageService()
    )

    var body: some Scene {
        WindowGroup {
            LaunchFrameRootView(viewModel: viewModel)
                .frame(minWidth: UIConstants.windowMinWidth, minHeight: UIConstants.windowMinHeight)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Project") { viewModel.newProject() }
                    .keyboardShortcut("n", modifiers: .command)
                Button("Open Project...") { viewModel.openProject() }
                    .keyboardShortcut("o", modifiers: .command)
                Menu("Open Recent Projects") {
                    if viewModel.recentProjectURLs.isEmpty {
                        Text("No recent projects")
                    } else {
                        ForEach(viewModel.recentProjectURLs, id: \.path) { url in
                            Button(url.lastPathComponent) {
                                viewModel.openRecentProject(url)
                            }
                        }
                    }
                }
            }

            CommandGroup(after: .saveItem) {
                Button("Save Project") { viewModel.saveProject() }
                    .keyboardShortcut("s", modifiers: .command)
                Button("Save Project As...") { viewModel.saveProjectAs() }
                    .keyboardShortcut("S", modifiers: [.command, .shift])
            }

            CommandMenu("Export") {
                Button("Export Selected Page") { viewModel.exportPNG() }
                    .keyboardShortcut("e", modifiers: .command)
                Button("Export Selected Set") { viewModel.exportAllPages() }
                    .keyboardShortcut("E", modifiers: [.command, .shift])
            }

            CommandMenu("Pages") {
                Button("Next Page") { viewModel.selectNextPageFromShortcut() }
                    .keyboardShortcut("]", modifiers: .command)
                Button("Previous Page") { viewModel.selectPreviousPageFromShortcut() }
                    .keyboardShortcut("[", modifiers: .command)
                Divider()
                Button("Duplicate Page") { viewModel.duplicateSelectedPageFromShortcut() }
                    .keyboardShortcut("d", modifiers: .command)
                Button("Add Page") { viewModel.addPageFromShortcut() }
                    .keyboardShortcut("n", modifiers: [.command, .option])
                Button("Delete Page") { viewModel.deleteSelectedPageWithConfirmation() }
                    .keyboardShortcut(.delete, modifiers: [])
            }

            CommandMenu("Sets") {
                Button("Next Set") { viewModel.selectNextSetFromShortcut() }
                    .keyboardShortcut("]", modifiers: [.command, .shift])
                Button("Previous Set") { viewModel.selectPreviousSetFromShortcut() }
                    .keyboardShortcut("[", modifiers: [.command, .shift])
                Divider()
                Button("Duplicate Set") { viewModel.duplicateSelectedSetFromShortcut() }
                    .keyboardShortcut("d", modifiers: [.command, .shift])
            }

            CommandMenu("Quick Actions") {
                Button("Apply Random Text Preset") { viewModel.applyRandomTextPresetQuickAction() }
                Button("Apply Selected Template") { viewModel.applySelectedTemplateQuickAction() }
                Button("Apply Selected Color Preset") { viewModel.applySelectedColorPresetQuickAction() }
                Divider()
                Button("Center Image") { viewModel.centerImage() }
                Button("Fit Image Width") { viewModel.fitImageToWidth() }
                Button("Fit Image Height") { viewModel.fitImageToHeight() }
                Button("Reset Image Transform") { viewModel.resetImageTransform() }
            }

            CommandMenu("Tools") {
                Button("Run Checklist") { viewModel.runValidation() }
                    .keyboardShortcut("r", modifiers: .command)
            }

            CommandGroup(replacing: .appInfo) {
                Button("About LaunchFrame") { viewModel.showAboutPanel = true }
            }

            CommandGroup(replacing: .help) {
                Button("Getting Started") { viewModel.showHelpPanel = true }
            }
        }
    }
}
