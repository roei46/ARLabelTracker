//
//  ContentView.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import SwiftUI

struct ARMainView<VM: ARViewModelProtocol>: View {
    @StateObject private var viewModel: VM
    
    init(viewModel: VM = ARViewModel()) {
          _viewModel = StateObject(wrappedValue: viewModel)
      }

    var body: some View {
        ZStack {
            // AR View
            ARViewContainer(viewModel: viewModel)
                .ignoresSafeArea()

            // UI Overlay
            VStack {
                // Top status bar
                TrackingStatusView(
                    trackingState: viewModel.trackingState,
                    planesDetected: viewModel.planesDetected,
                    labelCount: viewModel.labels.count,
                    hasLiDAR: viewModel.hasLiDAR
                )
                .padding(.top, 50)

                Spacer()

                // Instruction hint
                if viewModel.trackingState == .normal && viewModel.planesDetected > 0 && viewModel.labels.isEmpty {
                    Text("Tap on a surface to place a label")
                        .font(.callout)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            viewModel.startSession()
        }
        .onDisappear {
            viewModel.pauseSession()
        }
        .labelDialogs(viewModel: viewModel)
    }
}

#Preview {
    ARMainView()
}
