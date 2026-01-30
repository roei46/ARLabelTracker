//
//  ARLabelTrackerTests.swift
//  ARLabelTrackerTests
//
//  Created by roei baruch on 30/01/2026.
//

import Testing
import Foundation
@testable import ARLabelTracker
internal import ARKit

struct ARLabelTests {

    @Test func labelInitialization() {
        let anchorID = UUID()
        let label = ARLabel(name: "Test Label", anchorID: anchorID)

        #expect(label.name == "Test Label")
        #expect(label.anchorID == anchorID)
        #expect(label.id != anchorID) // id and anchorID should be different
    }

    @Test func labelNameCanBeUpdated() {
        var label = ARLabel(name: "Original", anchorID: UUID())
        label.name = "Updated"

        #expect(label.name == "Updated")
    }
}

struct ARTrackingStateTests {

    @Test func notAvailableDescription() {
        let state = ARTrackingState.notAvailable
        #expect(state.description == "AR Not Available")
    }

    @Test func normalDescription() {
        let state = ARTrackingState.normal
        #expect(state.description == "Tracking")
    }

    @Test func limitedInitializingDescription() {
        let state = ARTrackingState.limited(reason: .initializing)
        #expect(state.description == "Initializing...")
    }

    @Test func limitedExcessiveMotionDescription() {
        let state = ARTrackingState.limited(reason: .excessiveMotion)
        #expect(state.description == "Slow down")
    }

    @Test func limitedInsufficientFeaturesDescription() {
        let state = ARTrackingState.limited(reason: .insufficientFeatures)
        #expect(state.description == "More light needed")
    }

    @Test func stateEquality() {
        #expect(ARTrackingState.normal == ARTrackingState.normal)
        #expect(ARTrackingState.notAvailable == ARTrackingState.notAvailable)
        #expect(ARTrackingState.normal != ARTrackingState.notAvailable)
    }
}

struct RaycastHitResultTests {

    @Test func hitResultInitialization() {
        let position = SIMD3<Float>(1.0, 2.0, 3.0)
        let result = RaycastHitResult(position: position, anchor: nil)

        #expect(result.position.x == 1.0)
        #expect(result.position.y == 2.0)
        #expect(result.position.z == 3.0)
        #expect(result.anchor == nil)
    }
}
