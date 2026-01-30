//
//  TrackingStatusView.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import SwiftUI

struct TrackingStatusView: View {
    let trackingState: ARTrackingState
    let planesDetected: Int
    let labelCount: Int
    let hasLiDAR: Bool

    var body: some View {
        HStack(spacing: 12) {
            // Tracking indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                Text(trackingState.description)
                    .font(.caption)
                    .fontWeight(.medium)
            }

            Divider()
                .frame(height: 16)

            // Planes detected
            HStack(spacing: 4) {
                Image(systemName: "square.3.layers.3d")
                    .font(.caption)
                Text("\(planesDetected)")
                    .font(.caption)
                    .fontWeight(.medium)
            }

            // Labels count
            if labelCount > 0 {
                Divider()
                    .frame(height: 16)

                HStack(spacing: 4) {
                    Image(systemName: "tag.fill")
                        .font(.caption)
                    Text("\(labelCount)")
                        .font(.caption)
                        .fontWeight(.medium)
                }
            }

            // LiDAR indicator
            if hasLiDAR {
                Divider()
                    .frame(height: 16)

                HStack(spacing: 4) {
                    Image(systemName: "dot.radiowaves.left.and.right")
                        .font(.caption)
                        .foregroundColor(.purple)
                    Text("LiDAR")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.purple)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }

    private var statusColor: Color {
        switch trackingState {
        case .notAvailable:
            return .red
        case .limited:
            return .yellow
        case .normal:
            return .green
        }
    }
}
