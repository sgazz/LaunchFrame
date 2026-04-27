import SwiftUI

struct SetListView: View {
    @ObservedObject var viewModel: LaunchFrameViewModel
    var showContainer: Bool = true
    @State private var showDeleteSetConfirmation = false

    var body: some View {
        Group {
            if showContainer {
                GroupBox("Screenshot Sets") {
                    content
                }
            } else {
                content
            }
        }
        .help(TooltipStrings.Sets.section)
        .alert("Delete selected set", isPresented: $showDeleteSetConfirmation) {
            Button("Delete", role: .destructive) {
                viewModel.deleteSelectedSet()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action permanently removes the selected set and all its pages")
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: UIConstants.controlSpacing) {
            List(selection: selectionBinding) {
                ForEach(viewModel.sets) { set in
                    Text("\(set.name) · \(set.targetPlatformLabel)")
                        .tag(set.id)
                        .help(TooltipStrings.Sets.row)
                }
            }
            .frame(minHeight: 130, maxHeight: 190)
            .help(TooltipStrings.Sets.section)

            TextField("Set Name", text: viewModel.selectedSetNameBinding)
                .help(TooltipStrings.Sets.setNameField)
                .disabled(!viewModel.canRenameSet)
            TextField("App Name", text: viewModel.selectedSetAppNameBinding)
                .help(TooltipStrings.Sets.appNameField)
                .disabled(!viewModel.hasSelectedSet)
            TextField("Target Platform", text: viewModel.selectedSetPlatformBinding)
                .help(TooltipStrings.Sets.targetPlatformField)
                .disabled(!viewModel.hasSelectedSet)

            HStack(spacing: 8) {
                Button("Add Set") { viewModel.addSet() }
                    .help(TooltipStrings.Sets.addSet)
                Button("Duplicate Set") { viewModel.duplicateSelectedSet() }
                    .help(TooltipStrings.Sets.duplicateSet)
                    .disabled(!viewModel.canDuplicateSet)
                Button("Delete Set") { showDeleteSetConfirmation = true }
                    .help(TooltipStrings.Sets.deleteSet)
                    .disabled(!viewModel.canDeleteSet)
                Button("Rename Set") { viewModel.renameSelectedSet() }
                    .help(TooltipStrings.Sets.renameSet)
                    .disabled(!viewModel.canRenameSet)
            }
        }
    }

    private var selectionBinding: Binding<UUID?> {
        Binding(
            get: { viewModel.selectedSetID },
            set: { newValue in
                guard let newValue else { return }
                viewModel.selectSet(id: newValue)
            }
        )
    }
}
