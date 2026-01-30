//
//  ARViewContainer.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import SwiftUI
import RealityKit

struct ARViewContainer: UIViewRepresentable {
    let viewModel: any ARViewModelProtocol

    func makeUIView(context: Context) -> ARView {
        viewModel.getARView()
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // Updates handled by ARManager
    }
}
