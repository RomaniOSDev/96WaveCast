//
//  RootView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct RootView: View {
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "wavecast_has_seen_onboarding")

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
    }
}
