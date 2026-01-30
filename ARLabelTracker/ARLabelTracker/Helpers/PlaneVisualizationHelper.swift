//
//  PlaneVisualizationHelper.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import RealityKit
import UIKit

struct PlaneVisualizationHelper {

    // MARK: - Colors
    static let horizontalColor = UIColor(red: 0.3, green: 0.8, blue: 0.7, alpha: 1.0)  // Teal
    static let verticalColor = UIColor(red: 0.9, green: 0.6, blue: 0.3, alpha: 1.0)    // Orange

    // MARK: - Public Methods

    /// Creates an outline entity for a detected plane
    static func createOutline(width: Float, depth: Float, isHorizontal: Bool) -> Entity {
        let color = isHorizontal ? horizontalColor : verticalColor
        return createOutline(width: width, depth: depth, color: color)
    }

    /// Creates an outline entity with custom color
    static func createOutline(width: Float, depth: Float, color: UIColor) -> Entity {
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
}
