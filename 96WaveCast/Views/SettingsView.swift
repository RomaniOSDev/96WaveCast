//
//  SettingsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        List {
            Section {
                Button {
                    AppActions.rateApp()
                } label: {
                    Label("Rate us", systemImage: "star.fill")
                        .foregroundColor(.white)
                }

                Button {
                    AppActions.openPrivacyPolicy()
                } label: {
                    Label("Privacy", systemImage: "hand.raised.fill")
                        .foregroundColor(.white)
                }

                Button {
                    AppActions.openTerms()
                } label: {
                    Label("Terms", systemImage: "doc.text.fill")
                        .foregroundColor(.white)
                }
            } header: {
                Text("About").foregroundColor(.waveAccent)
            }
        }
        .scrollContentBackground(.hidden)
        .background(
            ZStack {
                LinearGradient.waveBackground
                RadialGradient.waveGlow
            }
        )
        .navigationTitle("Settings")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
    }
}
