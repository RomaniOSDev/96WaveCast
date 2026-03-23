//
//  SpotDetailView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SpotDetailView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    let spot: SurfSpot
    @Environment(\.dismiss) private var dismiss
    @State private var showEditSpot = false

    private var spotSessions: [SurfSession] {
        viewModel.sessions.filter { $0.spotId == spot.id }.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(spot.name)
                                .foregroundColor(.white)
                                .font(.largeTitle)
                                .bold()
                            if spot.isFavorite {
                                Image(systemName: "star.fill")
                                    .foregroundColor(.waveAccent)
                            }
                        }
                        Text(spot.location)
                            .foregroundColor(.waveGray)
                        if let notes = spot.notes, !notes.isEmpty {
                            Text(notes)
                                .foregroundColor(.waveGray)
                                .font(.subheadline)
                        }
                    }
                    .padding(.horizontal)

                    let stats = viewModel.getSpotStats(spot.id)
                    HStack(spacing: 16) {
                        StatCard(title: "Sessions", value: "\(stats.sessions)", icon: "figure.surfing", color: .waveAccent)
                        StatCard(title: "Avg Waves", value: String(format: "%.1f m", stats.avgWaveHeight), icon: "water.waves", color: .waveAccent)
                    }
                    .padding(.horizontal)

                    Text("Recent Sessions")
                        .foregroundColor(.waveAccent)
                        .font(.headline)
                        .padding(.horizontal)

                    ForEach(spotSessions.prefix(5)) { session in
                        SessionCard(session: session)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(
                ZStack {
                    LinearGradient.waveBackground
                    RadialGradient.waveGlow
                }
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.waveAccent)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Edit") {
                        showEditSpot = true
                    }
                    .foregroundColor(.waveAccent)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .sheet(isPresented: $showEditSpot) {
                EditSpotView(viewModel: viewModel, spot: spot) {
                    dismiss()
                }
            }
        }
    }
}
