# ARLabelTracker

## Overview
An iOS AR app for placing floating text labels on real-world surfaces. Labels stay anchored in place as you move around.

---

## Features
- Real-time AR camera feed
- Detects horizontal and vertical planes
- Tap anywhere on a detected surface to place a label
- Edit or delete labels by tapping them
- Status bar shows tracking state, plane count, and label count
- LiDAR support for placing labels on actual objects (not just flat planes)

---

## How It Works

### Architecture
- **SwiftUI** - UI layer
- **ARManager** - handles all ARKit/RealityKit logic
- **ViewModel** - bridges AR state to SwiftUI

The AR code is isolated in `ARManager` so the views stay clean.

### AR Stack
- **ARKit** - world tracking, plane detection, raycasting
- **RealityKit** - 3D rendering, anchors, text entities

### LiDAR (Bonus)
On LiDAR devices, the app uses `sceneReconstruction = .mesh` so you can place labels on curved surfaces like mugs or bottles, not just flat planes.

*Note: Tested on iPhone 13 (non-Pro) which lacks LiDAR. The fallback to plane-based placement was verified. LiDAR path is implemented but untested on physical LiDAR device.*

### Design Notes

**Why UIViewRepresentable for AR?**
There's no SwiftUI-native AR view. `ARView` is UIKit, so we wrap it.

**Why is updateUIView empty?**
ARManager pushes updates via Combine. SwiftUI doesn't need to drive the AR view.

**Why RealityKit entities for labels?**
Labels live in 3D world space (meters from origin). SwiftUI views are 2D screen pixels - they can't be anchored in AR.

**How does a label know where to go?**
Tap → raycast → hit point in 3D → create `AnchorEntity` at that position → attach label as child.

---

## Requirements
- iOS 26.0+
- Physical device (no simulator support for ARKit)
- Xcode 16+

---

## Setup
1. Open in Xcode
2. Select your device
3. Build and run

---

## Tests
Run unit tests with `Cmd+U`. Tests cover model initialization, tracking state descriptions, and equality checks.

---

## Limitations
- Labels don't persist between sessions
- Single user only
- No drag/resize gestures

---

## Future Ideas
- Persist labels with ARWorldMap
- Drag and resize
- Object recognition with Vision/Core ML
- Cloud anchors for multi-device

---

## Frameworks
- ARKit
- RealityKit
- SwiftUI
