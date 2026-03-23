//
//  StatItem.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct StatItem: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack {
            Image(systemName: icon)
                .foregroundColor(.waveAccent)
            Text(value)
                .foregroundColor(.white)
                .font(.headline)
            Text(title)
                .foregroundColor(.waveGray)
                .font(.caption2)
        }
        .frame(maxWidth: .infinity)
    }
}
