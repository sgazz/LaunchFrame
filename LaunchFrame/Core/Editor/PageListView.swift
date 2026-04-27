import SwiftUI

struct PageListView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    var showContainer: Bool = true
    @State private var showDeletePageConfirmation = false

    var body: some View {
        Group {
            if showContainer {
                GroupBox("Pages") {
                    content
                }
            } else {
                content
            }
        }
        .help(TooltipStrings.Pages.section)
        .alert("Delete selected page", isPresented: $showDeletePageConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deleteSelectedPage()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action permanently removes the selected page")
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            List(selection: selectionBinding) {
                ForEach(viewModel.pagesInSelectedSet) { page in
                    Text(page.name)
                        .tag(page.id)
                        .help(TooltipStrings.Pages.row)
                }
            }
            .frame(minHeight: 120, maxHeight: 180)
            .help(TooltipStrings.Pages.section)

            HStack(spacing: 8) {
                Button("Add") { viewModel.addPage() }
                    .help(TooltipStrings.Pages.addPage)
                Button("Duplicate") { viewModel.duplicateSelectedPage() }
                    .help(TooltipStrings.Pages.duplicatePage)
                    .disabled(!viewModel.canDuplicatePage)
                Button("Delete") { showDeletePageConfirmation = true }
                    .help(TooltipStrings.Pages.deletePage)
                    .disabled(!viewModel.canDeletePage)
            }

            HStack(spacing: 8) {
                Button("Move Up") { viewModel.moveSelectedPageUp() }
                    .help(TooltipStrings.Pages.moveUp)
                    .disabled(!viewModel.canMovePageUp)
                Button("Move Down") { viewModel.moveSelectedPageDown() }
                    .help(TooltipStrings.Pages.moveDown)
                    .disabled(!viewModel.canMovePageDown)
            }
        }
    }

    private var selectionBinding: Binding<UUID?> {
        Binding(
            get: { viewModel.selectedPageID },
            set: { newValue in
                guard let newValue else { return }
                viewModel.selectPage(id: newValue)
            }
        )
    }
}
