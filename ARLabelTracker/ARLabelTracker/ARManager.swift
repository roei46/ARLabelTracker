//
//  ARManager.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import Foundation
import ARKit
import RealityKit
import Combine
import UIKit

/// Represents the current AR tracking state
enum ARTrackingState: Equatable {
    case notAvailable
    case limited(reason: ARCamera.TrackingState.Reason?)
    case normal

    var description: String {
        switch self {
        case .notAvailable:
            return "AR Not Available"
        case .limited(let reason):
            switch reason {
            case .initializing:
                return "Initializing..."
            case .excessiveMotion:
                return "Slow down"
            case .insufficientFeatures:
                return "More light needed"
            case .relocalizing:
                return "Relocalizing..."
            case .none:
                return "Limited tracking"
            @unknown default:
                return "Limited tracking"
            }
        case .normal:
            return "Tracking"
        }
    }
}

/// Result of a raycast hit
struct RaycastHitResult {
    let position: SIMD3<Float>
    let anchor: ARAnchor?
}

final class ARManager: NSObject, ObservableObject {

    // MARK: - Published Properties
    @Published private(set) var trackingState: ARTrackingState = .notAvailable
    @Published private(set) var planesDetected: Int = 0

    // MARK: - Callbacks
    var onTapHit: ((RaycastHitResult) -> Void)?
    var onLabelTapped: ((UUID) -> Void)?

    // MARK: - AR Components
    private(set) var arView: ARView?

    // MARK: - Plane Visualization
    private var planeAnchors: [UUID: AnchorEntity] = [:]
    private var planeSizes: [UUID: (Float, Float)] = [:]

    // MARK: - Label Management
    private var labelAnchors: [UUID: AnchorEntity] = [:]
    private var anchorToLabelID: [ObjectIdentifier: UUID] = [:]

    // MARK: - LiDAR Support
    @Published private(set) var hasLiDAR: Bool = false

    // MARK: - Throttling
    private var lastTrackingUpdate: CFAbsoluteTime = 0

    // MARK: - Configuration
    private func makeConfiguration() -> ARWorldTrackingConfiguration {
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        config.environmentTexturing = .automatic

        // Enable scene reconstruction if LiDAR is available
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            config.sceneReconstruction = .mesh
            hasLiDAR = true
        }

        return config
    }

    // MARK: - Initialization
    override init() {
        super.init()
    }

    // MARK: - Public Methods

    /// Sets up the ARView and starts the session
    func setupARView() -> ARView {
        let arView = ARView(frame: .zero)
        arView.session.delegate = self
        arView.debugOptions = []

        // Add tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        arView.addGestureRecognizer(tapGesture)

        self.arView = arView
        return arView
    }

    /// Starts the AR session
    func startSession() {
        arView?.session.run(makeConfiguration(), options: [.resetTracking, .removeExistingAnchors])
        planeAnchors.removeAll()
        planeSizes.removeAll()
        labelAnchors.removeAll()
        anchorToLabelID.removeAll()
        lastTrackingUpdate = 0
        DispatchQueue.main.async { [weak self] in
            self?.planesDetected = 0
        }
    }

    /// Pauses the AR session
    func pauseSession() {
        arView?.session.pause()
    }

    /// Places a label at the given position
    func placeLabel(text: String, at position: SIMD3<Float>) -> UUID {
        guard let arView = arView else { return UUID() }

        // Create unique ID for this label
        let labelID = UUID()

        // Create anchor at position
        let anchor = AnchorEntity(world: position)
        anchor.name = "label_\(labelID.uuidString)"

        // Create label entity - position well above surface
        let labelEntity = LabelEntityBuilder.create(text: text)
        labelEntity.position.y = 0.05

        anchor.addChild(labelEntity)
        arView.scene.addAnchor(anchor)

        labelAnchors[labelID] = anchor
        anchorToLabelID[ObjectIdentifier(anchor)] = labelID

        return labelID
    }

    /// Updates label text
    func updateLabel(labelID: UUID, newText: String) {
        guard let anchor = labelAnchors[labelID] else { return }

        // Remove old label entity
        anchor.children.removeAll()

        // Create new label with updated text
        let newLabelEntity = LabelEntityBuilder.create(text: newText)
        newLabelEntity.position.y = 0.05

        anchor.addChild(newLabelEntity)
    }

    /// Removes a label
    func removeLabel(labelID: UUID) {
        guard let anchor = labelAnchors[labelID] else { return }
        anchorToLabelID.removeValue(forKey: ObjectIdentifier(anchor))
        anchor.removeFromParent()
        labelAnchors.removeValue(forKey: labelID)
    }

    /// Gets the label ID at the given screen point
    func getLabelID(at point: CGPoint) -> UUID? {
        guard let arView = arView else { return nil }

        // First try entity hit testing
        let hits = arView.entities(at: point)
        for entity in hits {
            var current: Entity? = entity
            while let e = current {
                if let anchor = e as? AnchorEntity,
                   let labelID = anchorToLabelID[ObjectIdentifier(anchor)] {
                    return labelID
                }
                current = e.parent
            }
        }

        // Fallback: check screen proximity to label positions
        let tapRadius: CGFloat = 50.0
        for (labelID, anchor) in labelAnchors {
            let worldPos = anchor.position(relativeTo: nil)
            let screenPos = arView.project(worldPos)
            if let screenPos = screenPos {
                let distance = hypot(point.x - screenPos.x, point.y - screenPos.y)
                if distance < tapRadius {
                    return labelID
                }
            }
        }

        return nil
    }

    // MARK: - Private Methods

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let arView = arView else { return }
        let location = gesture.location(in: arView)

        // First check if tapped on existing label
        if let labelID = getLabelID(at: location) {
            onLabelTapped?(labelID)
            return
        }

        // Try raycast
        if let result = performRaycast(at: location) {
            onTapHit?(result)
        }
    }

    private func performRaycast(at point: CGPoint) -> RaycastHitResult? {
        guard let arView = arView else { return nil }

        // LiDAR Enhanced Placement:
        // When LiDAR is available, use estimatedPlane which leverages the scene mesh
        // to place labels on actual object surfaces (mugs, bottles, etc.)
        // not just detected flat planes
        if hasLiDAR {
            // Try estimated plane first - uses LiDAR depth for accurate surface detection
            let meshResults = arView.raycast(from: point, allowing: .estimatedPlane, alignment: .any)
            if let first = meshResults.first {
                let position = SIMD3<Float>(
                    first.worldTransform.columns.3.x,
                    first.worldTransform.columns.3.y,
                    first.worldTransform.columns.3.z
                )
                return RaycastHitResult(position: position, anchor: first.anchor)
            }
        }

        // Fallback: plane-based raycast (works on all devices)
        // Labels will be placed on detected flat surfaces only
        let planeResults = arView.raycast(from: point, allowing: .existingPlaneGeometry, alignment: .any)
        if let first = planeResults.first {
            let position = SIMD3<Float>(
                first.worldTransform.columns.3.x,
                first.worldTransform.columns.3.y,
                first.worldTransform.columns.3.z
            )
            return RaycastHitResult(position: position, anchor: first.anchor)
        }

        return nil
    }

    private func addPlaneVisualization(for anchor: ARPlaneAnchor) {
        guard let arView = arView else { return }

        let extent = anchor.planeExtent
        let width = extent.width
        let depth = extent.height

        let color: UIColor = anchor.alignment == .horizontal
            ? UIColor(red: 0.3, green: 0.8, blue: 0.7, alpha: 1.0)
            : UIColor(red: 0.9, green: 0.6, blue: 0.3, alpha: 1.0)

        // Create outline using 4 edge boxes
        let borderEntity = createPlaneOutline(width: width, depth: depth, color: color)

        // Position at anchor
        let anchorEntity = AnchorEntity(anchor: anchor)
        anchorEntity.addChild(borderEntity)

        arView.scene.addAnchor(anchorEntity)
        planeAnchors[anchor.identifier] = anchorEntity
        planeSizes[anchor.identifier] = (width, depth)
    }

    private func createPlaneOutline(width: Float, depth: Float, color: UIColor) -> Entity {
        let container = Entity()
        let thickness: Float = 0.006

        var material = UnlitMaterial()
        material.color = .init(tint: color)

        let hMesh = MeshResource.generateBox(width: width, height: thickness, depth: thickness)
        let vMesh = MeshResource.generateBox(width: thickness, height: thickness, depth: depth)

        let topEdge = ModelEntity(mesh: hMesh, materials: [material])
        topEdge.position = SIMD3(0, 0, -depth / 2)

        let bottomEdge = ModelEntity(mesh: hMesh, materials: [material])
        bottomEdge.position = SIMD3(0, 0, depth / 2)

        let leftEdge = ModelEntity(mesh: vMesh, materials: [material])
        leftEdge.position = SIMD3(-width / 2, 0, 0)

        let rightEdge = ModelEntity(mesh: vMesh, materials: [material])
        rightEdge.position = SIMD3(width / 2, 0, 0)

        container.addChild(topEdge)
        container.addChild(bottomEdge)
        container.addChild(leftEdge)
        container.addChild(rightEdge)

        return container
    }

    private func updatePlaneVisualization(for anchor: ARPlaneAnchor) {
        guard let anchorEntity = planeAnchors[anchor.identifier] else { return }

        let extent = anchor.planeExtent
        let newWidth = extent.width
        let newDepth = extent.height

        // Only update if size changed significantly (>25%)
        if let (oldWidth, oldDepth) = planeSizes[anchor.identifier] {
            let widthChange = abs(newWidth - oldWidth) / max(oldWidth, 0.01)
            let depthChange = abs(newDepth - oldDepth) / max(oldDepth, 0.01)
            if widthChange < 0.25 && depthChange < 0.25 {
                return
            }
        }

        // Remove old outline and create new one
        anchorEntity.children.removeAll()

        let color: UIColor = anchor.alignment == .horizontal
            ? UIColor(red: 0.3, green: 0.8, blue: 0.7, alpha: 1.0)
            : UIColor(red: 0.9, green: 0.6, blue: 0.3, alpha: 1.0)
        let borderEntity = createPlaneOutline(width: newWidth, depth: newDepth, color: color)
        anchorEntity.addChild(borderEntity)
        planeSizes[anchor.identifier] = (newWidth, newDepth)
    }

    private func removePlaneVisualization(for anchorID: UUID) {
        guard let anchorEntity = planeAnchors[anchorID] else { return }
        anchorEntity.removeFromParent()
        planeAnchors.removeValue(forKey: anchorID)
        planeSizes.removeValue(forKey: anchorID)
    }
}

// MARK: - ARSessionDelegate
extension ARManager: ARSessionDelegate {

    func session(_ session: ARSession, didUpdate frame: ARFrame) {
        // Throttle updates to max 2 per second (no allocations)
        let now = CFAbsoluteTimeGetCurrent()
        guard now - lastTrackingUpdate > 0.5 else { return }
        lastTrackingUpdate = now

        let newState: ARTrackingState
        switch frame.camera.trackingState {
        case .notAvailable:
            newState = .notAvailable
        case .limited(let reason):
            newState = .limited(reason: reason)
        case .normal:
            newState = .normal
        }

        // Only update if changed
        if newState != trackingState {
            DispatchQueue.main.async { [weak self] in
                self?.trackingState = newState
            }
        }
    }

    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        for anchor in anchors {
            if let planeAnchor = anchor as? ARPlaneAnchor {
                addPlaneVisualization(for: planeAnchor)
                DispatchQueue.main.async { [weak self] in
                    self?.planesDetected += 1
                }
            }
        }
    }

    func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        for anchor in anchors {
            if let planeAnchor = anchor as? ARPlaneAnchor {
                updatePlaneVisualization(for: planeAnchor)
            }
        }
    }

    func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
        for anchor in anchors {
            if anchor is ARPlaneAnchor {
                removePlaneVisualization(for: anchor.identifier)
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.planesDetected = max(0, self.planesDetected - 1)
                }
            }
        }
    }
}
