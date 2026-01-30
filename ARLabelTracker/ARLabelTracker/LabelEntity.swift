//
//  LabelEntity.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import Foundation
import RealityKit
import UIKit

/// Represents a placed label in the AR scene
struct ARLabel: Identifiable {
    let id: UUID
    var name: String
    let anchorID: UUID

    init(id: UUID = UUID(), name: String, anchorID: UUID) {
        self.id = id
        self.name = name
        self.anchorID = anchorID
    }
}

/// Creates a floating text label entity for AR
final class LabelEntityBuilder {

    // Cached materials (created once, reused)
    private static let whiteMaterial: UnlitMaterial = {
        var m = UnlitMaterial()
        m.color = .init(tint: .white)
        return m
    }()

    private static let bgMaterial: UnlitMaterial = {
        var m = UnlitMaterial()
        m.color = .init(tint: UIColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 0.95))
        return m
    }()

    private static let borderMaterial: UnlitMaterial = {
        var m = UnlitMaterial()
        // Nice purple/violet color
        m.color = .init(tint: UIColor(red: 0.6, green: 0.4, blue: 1.0, alpha: 1.0))
        return m
    }()

    /// Pre-warm text mesh generation (call on app start to reduce first-label lag)
    static func warmUp() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            _ = MeshResource.generateText("W", extrusionDepth: 0.001, font: .systemFont(ofSize: 0.04))
        }
    }

    /// Creates a label entity with the given text
    static func create(text: String) -> ModelEntity {
        // Create text mesh
        let textMesh = MeshResource.generateText(
            text,
            extrusionDepth: 0.001,
            font: .systemFont(ofSize: 0.04, weight: .medium),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )

        let textEntity = ModelEntity(mesh: textMesh, materials: [whiteMaterial])

        // Center the text
        let bounds = textMesh.bounds
        textEntity.position.x = -bounds.center.x
        textEntity.position.y = -bounds.center.y

        // Create background
        let padding: Float = 0.012
        let bgWidth = bounds.extents.x + padding * 2
        let bgHeight = bounds.extents.y + padding * 2

        let bgMesh = MeshResource.generatePlane(width: bgWidth, depth: bgHeight)
        let bgEntity = ModelEntity(mesh: bgMesh, materials: [bgMaterial])
        bgEntity.position.z = -0.001

        // Border - 4 edges around the background (like a frame)
        let borderThickness: Float = 0.004
        let borderDepth: Float = 0.002

        let hMesh = MeshResource.generateBox(width: bgWidth + borderThickness * 2, height: borderThickness, depth: borderDepth)
        let vMesh = MeshResource.generateBox(width: borderThickness, height: bgHeight, depth: borderDepth)

        let topBorder = ModelEntity(mesh: hMesh, materials: [borderMaterial])
        topBorder.position = SIMD3(0, bgHeight / 2 + borderThickness / 2, 0)

        let bottomBorder = ModelEntity(mesh: hMesh, materials: [borderMaterial])
        bottomBorder.position = SIMD3(0, -bgHeight / 2 - borderThickness / 2, 0)

        let leftBorder = ModelEntity(mesh: vMesh, materials: [borderMaterial])
        leftBorder.position = SIMD3(-bgWidth / 2 - borderThickness / 2, 0, 0)

        let rightBorder = ModelEntity(mesh: vMesh, materials: [borderMaterial])
        rightBorder.position = SIMD3(bgWidth / 2 + borderThickness / 2, 0, 0)

        // Container entity
        let container = ModelEntity()
        container.addChild(bgEntity)
        container.addChild(topBorder)
        container.addChild(bottomBorder)
        container.addChild(leftBorder)
        container.addChild(rightBorder)
        container.addChild(textEntity)

        // Add collision for tap detection
        let collisionShape = ShapeResource.generateBox(width: bgWidth + 0.02, height: bgHeight + 0.02, depth: 0.02)
        container.components.set(CollisionComponent(shapes: [collisionShape]))

        // Billboard - always faces camera
        container.components.set(BillboardComponent())

        return container
    }
}
