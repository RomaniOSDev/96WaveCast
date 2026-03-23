//
//  ConditionBox.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct ConditionBox: View {
    let title: String
    let value: String
    let subtitle: String?
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(.waveAccent)
                .font(.title2)

            Text(title)
                .foregroundColor(.waveGray)
                .font(.caption)

            Text(value)
                .foregroundColor(.white)
                .font(.headline)
                .multilineTextAlignment(.center)

            if let subtitle = subtitle {
                Text(subtitle)
                    .foregroundColor(.waveGray)
                    .font(.caption2)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient.waveCardGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.waveCardHighlight, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 2)
    }
}
