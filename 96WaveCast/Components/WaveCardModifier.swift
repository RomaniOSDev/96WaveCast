//
//  WaveCardModifier.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct WaveCardStyle: ViewModifier {
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(LinearGradient.waveCardGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.waveCardHighlight, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.4), radius: 12, x: 0, y: 4)
            .shadow(color: Color.waveAccent.opacity(0.08), radius: 20, x: 0, y: 0)
    }
}

struct WaveCardStyleCompact: ViewModifier {
    var cornerRadius: CGFloat = 12
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(LinearGradient.waveCardGradient)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.waveCardHighlight, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 3)
    }
}

struct WaveAccentButtonStyle: ViewModifier {
    var cornerRadius: CGFloat = 12

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(LinearGradient.waveAccentButton)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: Color.waveAccent.opacity(0.35), radius: 8, x: 0, y: 4)
    }
}

extension View {
    func waveCard(cornerRadius: CGFloat = 16, padding: CGFloat = 20) -> some View {
        modifier(WaveCardStyle(cornerRadius: cornerRadius, padding: padding))
    }

    func waveCardCompact(cornerRadius: CGFloat = 12, padding: CGFloat = 16) -> some View {
        modifier(WaveCardStyleCompact(cornerRadius: cornerRadius, padding: padding))
    }

    func waveAccentButton(cornerRadius: CGFloat = 12) -> some View {
        modifier(WaveAccentButtonStyle(cornerRadius: cornerRadius))
    }
}
