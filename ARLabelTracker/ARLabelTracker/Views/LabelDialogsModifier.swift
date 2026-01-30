//
//  LabelDialogsModifier.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import SwiftUI

struct LabelDialogsModifier<VM: ARViewModelProtocol>: ViewModifier {
    @ObservedObject var viewModel: VM

    @State private var labelText: String = ""
    @State private var showEditAlert: Bool = false
    @State private var editText: String = ""
    @State private var editingLabelID: UUID?

    private var showLabelActions: Binding<Bool> {
        Binding(
            get: { viewModel.selectedLabelID != nil && !showEditAlert },
            set: { if !$0 && !showEditAlert { viewModel.selectedLabelID = nil } }
        )
    }

    private var selectedLabelName: String {
        guard let id = viewModel.selectedLabelID,
              let label = viewModel.labels.first(where: { $0.anchorID == id }) else {
            return "Label"
        }
        return label.name
    }

    func body(content: Content) -> some View {
        content
            // Create new label alert
            .alert("New Label", isPresented: $viewModel.showLabelInput) {
                TextField("Label name", text: $labelText)
                Button("Cancel", role: .cancel) {
                    labelText = ""
                    viewModel.cancelLabelCreation()
                }
                Button("Create") {
                    if !labelText.isEmpty {
                        viewModel.createLabel(name: labelText)
                    }
                    labelText = ""
                }
            } message: {
                Text("Enter a name for this label")
            }
            // Label actions sheet
            .confirmationDialog(selectedLabelName, isPresented: showLabelActions, titleVisibility: .visible) {
                Button("Edit") {
                    editingLabelID = viewModel.selectedLabelID
                    editText = selectedLabelName
                    showEditAlert = true
                }
                Button("Delete", role: .destructive) {
                    if let id = viewModel.selectedLabelID {
                        viewModel.deleteLabel(id: id)
                    }
                }
                Button("Cancel", role: .cancel) {
                    viewModel.selectedLabelID = nil
                }
            }
            // Edit label alert
            .alert("Edit Label", isPresented: $showEditAlert) {
                TextField("Label name", text: $editText)
                Button("Cancel", role: .cancel) {
                    editText = ""
                    editingLabelID = nil
                    viewModel.selectedLabelID = nil
                }
                Button("Save") {
                    if !editText.isEmpty, let id = editingLabelID {
                        viewModel.updateLabel(id: id, newName: editText)
                    }
                    editText = ""
                    editingLabelID = nil
                    viewModel.selectedLabelID = nil
                }
            } message: {
                Text("Enter a new name")
            }
    }
}

extension View {
    func labelDialogs<VM: ARViewModelProtocol>(viewModel: VM) -> some View {
        modifier(LabelDialogsModifier(viewModel: viewModel))
    }
}
