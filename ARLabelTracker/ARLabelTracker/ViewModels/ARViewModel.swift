//
//  ARViewModel.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import Foundation
import Combine
import RealityKit

protocol ARViewModelProtocol: AnyObject, ObservableObject {
    var trackingState: ARTrackingState { get set }
    var planesDetected: Int { get set }
    var labels: [ARLabel] { get set }
    var hasLiDAR: Bool { get set }
    var showLabelInput: Bool { get set }
    var selectedLabelID: UUID? { get set }
    
    func getARView() -> ARView
    func startSession()
    func pauseSession()
    func cancelLabelCreation()
    func createLabel(name: String)
    func updateLabel(id: UUID, newName: String)
    func deleteLabel(id: UUID)
}

final class ARViewModel: ARViewModelProtocol {

    // MARK: - Published Properties
    @Published var trackingState: ARTrackingState = .notAvailable
    @Published var planesDetected: Int = 0
    @Published var labels: [ARLabel] = []
    @Published var hasLiDAR: Bool = false

    // MARK: - UI State
    @Published var showLabelInput: Bool = false
    @Published var pendingLabelPosition: SIMD3<Float>?
    @Published var selectedLabelID: UUID?

    // MARK: - Dependencies
    let arManager: ARManager

    // MARK: - Private
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Initialization
    init(arManager: ARManager = ARManager()) {
        self.arManager = arManager
        setupBindings()
        setupTapHandler()
    }

    // MARK: - Private Methods
    private func setupBindings() {
        arManager.$trackingState
            .receive(on: DispatchQueue.main)
            .assign(to: &$trackingState)

        arManager.$planesDetected
            .receive(on: DispatchQueue.main)
            .assign(to: &$planesDetected)

        arManager.$hasLiDAR
            .receive(on: DispatchQueue.main)
            .assign(to: &$hasLiDAR)
    }

    private func setupTapHandler() {
        arManager.onTapHit = { [weak self] result in
            DispatchQueue.main.async {
                self?.pendingLabelPosition = result.position
                self?.showLabelInput = true
            }
        }

        arManager.onLabelTapped = { [weak self] labelID in
            DispatchQueue.main.async {
                self?.selectedLabelID = labelID
            }
        }
    }

    // MARK: - Public Methods

    /// Returns the configured ARView
    func getARView() -> ARView {
        arManager.setupARView()
    }

    /// Starts the AR session
    func startSession() {
        arManager.startSession()
        labels.removeAll()
        selectedLabelID = nil
    }

    /// Pauses the AR session
    func pauseSession() {
        arManager.pauseSession()
    }

    /// Creates a new label at the pending position
    func createLabel(name: String) {
        guard let position = pendingLabelPosition else { return }

        let anchorID = arManager.placeLabel(text: name, at: position)
        let label = ARLabel(name: name, anchorID: anchorID)
        labels.append(label)

        // Reset state
        pendingLabelPosition = nil
        showLabelInput = false
    }

    /// Updates an existing label's name
    func updateLabel(id: UUID, newName: String) {
        guard let index = labels.firstIndex(where: { $0.anchorID == id }) else { return }

        labels[index].name = newName
        arManager.updateLabel(labelID: id, newText: newName)
    }

    /// Deletes a label
    func deleteLabel(id: UUID) {
        guard let index = labels.firstIndex(where: { $0.anchorID == id }) else { return }

        arManager.removeLabel(labelID: id)
        labels.remove(at: index)
        selectedLabelID = nil
    }

    /// Cancels label creation
    func cancelLabelCreation() {
        pendingLabelPosition = nil
        showLabelInput = false
    }
}
