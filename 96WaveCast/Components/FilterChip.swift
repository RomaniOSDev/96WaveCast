//
//  FilterChip.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//
import SwiftUI

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Group {
                        if isSelected {
                            LinearGradient.waveAccentButton
                        } else {
                            LinearGradient.waveCardGradient
                        }
                    }
                )
                .foregroundColor(isSelected ? .waveBackground : .waveAccent)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color.waveAccent.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: isSelected ? Color.waveAccent.opacity(0.25) : Color.black.opacity(0.25), radius: isSelected ? 6 : 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}
