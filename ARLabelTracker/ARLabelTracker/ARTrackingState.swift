//
//  ARTrackingState.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import Foundation
import ARKit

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
