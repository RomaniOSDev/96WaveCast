//
//  Color+WaveCast.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

extension Color {
    /// Main background (ocean depth) - #090F1E
    static let waveBackground = Color(red: 0.035, green: 0.059, blue: 0.118)

    /// Card/section background (deep sea) - #1A2339
    static let waveCard = Color(red: 0.102, green: 0.137, blue: 0.224)

    /// Accent blue (waves, good conditions) - #01A2FF
    static let waveAccent = Color(red: 0.004, green: 0.635, blue: 1.0)

    /// Secondary/muted text
    static let waveGray = Color.white.opacity(0.6)

    /// Darker card for depth
    static let waveCardDark = Color(red: 0.06, green: 0.09, blue: 0.16)

    /// Light edge for card highlight
    static let waveCardHighlight = Color.white.opacity(0.06)

    /// Accent glow
    static let waveAccentGlow = Color(red: 0.004, green: 0.635, blue: 1.0).opacity(0.4)
}

// MARK: - Gradients
extension LinearGradient {
    static let waveBackground = LinearGradient(
        colors: [
            Color(red: 0.06, green: 0.10, blue: 0.20),
            Color.waveBackground
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let waveCardGradient = LinearGradient(
        colors: [
            Color(red: 0.14, green: 0.18, blue: 0.30),
            Color.waveCard,
            Color.waveCardDark
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let waveAccentGradient = LinearGradient(
        colors: [
            Color(red: 0.2, green: 0.7, blue: 1.0),
            Color.waveAccent
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let waveAccentButton = LinearGradient(
        colors: [
            Color(red: 0.15, green: 0.68, blue: 1.0),
            Color(red: 0.0, green: 0.55, blue: 0.95)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Radially gradient for ambient glow
extension RadialGradient {
    static let waveGlow = RadialGradient(
        colors: [
            Color.waveAccent.opacity(0.15),
            Color.clear
        ],
        center: .center,
        startRadius: 0,
        endRadius: 200
    )
}
