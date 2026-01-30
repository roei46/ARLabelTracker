# ARLabelTracker

## Overview
ARLabelTracker is an iOS augmented reality application that allows users to place persistent, floating text labels on real-world surfaces. Labels remain spatially anchored as the user moves around the environment, enabling intuitive identification of physical objects through AR.

The app is built as a focused technical assessment showcasing ARKit fundamentals, clean architecture, and pragmatic engineering decisions.

---

## Features
- Real-time camera feed with AR tracking
- Horizontal and vertical plane detection
- Tap-to-place 3D text labels in the real world
- Persistent world anchoring using AR anchors
- Multiple labels per environment
- AR session tracking state feedback (normal / limited / unavailable)
- Enhanced placement accuracy on LiDAR-enabled devices using scene mesh reconstruction
- Graceful fallback to plane-based placement on unsupported devices

---

## Technical Approach

### Architecture
The app uses a clear separation of concerns:
- **SwiftUI** for UI composition and state-driven rendering
- **ARManager** to encapsulate all ARKit and RealityKit responsibilities
- **ViewModel** responsible only for UI state and user intent

This avoids mixing AR rendering logic with presentation or UI state and keeps the codebase easy to reason about and extend.

### AR Implementation
- **ARKit** is used for world tracking, plane detection, raycasting, and optional scene mesh reconstruction
- **RealityKit** is used for rendering, anchors, and 3D text entities
- Labels are placed using raycasting results and anchored

### LiDAR Support (Bonus)
On devices that support LiDAR, the app enables `sceneReconstruction = .mesh` to improve placement accuracy. Raycasts naturally intersect with reconstructed geometry, allowing labels to be placed directly on real object surfaces instead of estimated planes.

---

## Requirements
- iOS 16.0+
- Physical iOS device (ARKit is not supported on the simulator)
- Xcode 15 or newer recommended

---

## Setup Instructions
1. Open the project in Xcode
2. Select a physical iOS device
3. Ensure camera permissions are enabled
4. Build and run

No additional setup or configuration is required.

---

## Known Limitations
- Labels are not persisted between app launches
- No multi-user or shared AR sessions
- Basic label interaction only (no drag or resize)

---

## Possible Improvements
With additional time, the following enhancements could be added:
- Persistence of labels using ARWorldMap or local storage
- Label selection, editing, and deletion gestures
- Visual indicators for selected labels
- Automatic object recognition and label suggestions using Vision + Core ML
- Cloud anchors for shared multi-device experiences

---

## Assumptions
- Single-user, single-session usage
- Manual label placement by the user (no automatic object detection)
- Indoor environment with sufficient lighting and visible surfaces

---

## Dependencies
- ARKit
- RealityKit
- SwiftUI
- UIKit

