//
//  ARLabelTrackerApp.swift
//  ARLabelTracker
//
//  Created by roei baruch on 30/01/2026.
//

import SwiftUI

@main
struct ARLabelTrackerApp: App {

    init() {
        // Pre-warm text mesh generation to reduce first-label lag
        LabelEntityBuilder.warmUp()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
