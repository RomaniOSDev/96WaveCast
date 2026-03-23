//
//  SpotsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SpotsView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var selectedSpot: SurfSpot?
    @State private var showAddSpot = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.spots) { spot in
                        SpotCard(spot: spot, stats: viewModel.getSpotStats(spot.id))
                            .onTapGesture {
                                selectedSpot = spot
                            }
                            .contextMenu {
                                Button {
                                    viewModel.toggleFavoriteSpot(spot)
                                } label: {
                                    Label(spot.isFavorite ? "Remove from Favorites" : "Add to Favorites", systemImage: "star")
                                }
                                if viewModel.canDeleteSpot(spot) {
                                    Button(role: .destructive) {
                                        viewModel.deleteSpot(spot)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                    }
                }
                .padding()
            }
            .background(
                ZStack {
                    LinearGradient.waveBackground
                    RadialGradient.waveGlow
                }
            )
            .navigationTitle("Spots")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddSpot = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.waveAccent)
                    }
                }
            }
            .sheet(item: $selectedSpot) { spot in
                SpotDetailView(viewModel: viewModel, spot: spot)
            }
            .sheet(isPresented: $showAddSpot) {
                AddSpotView(viewModel: viewModel)
            }
        }
    }
}

struct SpotCard: View {
    let spot: SurfSpot
    let stats: (sessions: Int, avgWaveHeight: Double)

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(spot.name)
                        .foregroundColor(.white)
                        .font(.headline)
                    if spot.isFavorite {
                        Image(systemName: "star.fill")
                            .foregroundColor(.waveAccent)
                            .font(.caption)
                    }
                }

                Text(spot.location)
                    .foregroundColor(.waveGray)
                    .font(.caption)

                if let notes = spot.notes, !notes.isEmpty {
                    Text(notes)
                        .foregroundColor(.waveGray)
                        .font(.caption2)
                        .lineLimit(1)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(stats.sessions) sessions")
                    .foregroundColor(.waveAccent)
                    .font(.caption)
                Text("Avg \(String(format: "%.1f", stats.avgWaveHeight)) m")
                    .foregroundColor(.white)
                    .font(.caption2)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient.waveCardGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.waveCardHighlight, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 3)
    }
}
