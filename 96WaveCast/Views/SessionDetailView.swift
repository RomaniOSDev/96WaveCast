//
//  SessionDetailView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SessionDetailView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    let session: SurfSession
    @Environment(\.dismiss) private var dismiss
    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 4) {
                        Text(session.spotName)
                            .foregroundColor(.white)
                            .font(.largeTitle)
                            .bold()

                        Text(session.date.waveCastFormatted())
                            .foregroundColor(.waveGray)

                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= session.quality.rawValue ? "star.fill" : "star")
                                    .foregroundColor(.waveAccent)
                                    .font(.title2)
                            }
                        }
                        .padding(.top, 4)
                        if viewModel.sessionMatchesDesiredConditions(session) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.waveAccent)
                                Text("Matched desired conditions")
                                    .foregroundColor(.waveGray)
                                    .font(.caption)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding()

                    // Conditions grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ConditionBox(
                            title: "Waves",
                            value: String(format: "%.1f m", session.waveHeight),
                            subtitle: session.wavePeriod != nil ? "Period \(session.wavePeriod!)s" : nil,
                            icon: "water.waves"
                        )
                        ConditionBox(
                            title: "Wind",
                            value: session.windDirection.rawValue,
                            subtitle: session.windSpeed != nil ? "\(session.windSpeed!) kts" : nil,
                            icon: session.windDirection.icon
                        )
                        ConditionBox(
                            title: "Temp",
                            value: "\(session.waterTemperature)°C",
                            subtitle: "Air \(session.airTemperature)°C",
                            icon: "thermometer"
                        )
                        ConditionBox(
                            title: "Tide",
                            value: session.tide ?? "—",
                            subtitle: nil,
                            icon: "water"
                        )
                    }
                    .padding(.horizontal)

                    // Session stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Session")
                            .foregroundColor(.waveAccent)
                            .font(.headline)

                        HStack {
                            StatItem(title: "Duration", value: "\(session.sessionDuration) min", icon: "clock")
                            StatItem(title: "Waves caught", value: "\(session.wavesCaught)", icon: "figure.surfing")
                            if let crowd = session.crowdLevel {
                                StatItem(title: "Crowd", value: "\(crowd)/5", icon: "person.2")
                            }
                        }

                        if let board = session.boardUsed {
                            HStack {
                                Image(systemName: "surfboard")
                                    .foregroundColor(.waveAccent)
                                Text("Board: \(board)")
                                    .foregroundColor(.white)
                            }
                        }

                        if let wetsuit = session.wetsuitThickness {
                            HStack {
                                Image(systemName: "tshirt")
                                    .foregroundColor(.waveAccent)
                                Text("Wetsuit: \(wetsuit)")
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .waveCard(cornerRadius: 14, padding: 20)
                    .padding(.horizontal)

                    // Notes
                    VStack(alignment: .leading, spacing: 8) {
                        if let best = session.bestWaveDescription, !best.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Best Wave")
                                    .foregroundColor(.waveAccent)
                                    .font(.headline)
                                Text(best)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(LinearGradient.waveCardGradient)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.waveCardHighlight, lineWidth: 1)
                                    )
                                    .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                            }
                        }

                        if let notes = session.notes, !notes.isEmpty {
                            VStack(alignment: .leading) {
                                Text("Notes")
                                    .foregroundColor(.waveAccent)
                                    .font(.headline)
                                Text(notes)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(LinearGradient.waveCardGradient)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(Color.waveCardHighlight, lineWidth: 1)
                                    )
                                    .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                            }
                        }
                    }
                    .padding(.horizontal)

                    // Actions
                    HStack(spacing: 16) {
                        Button("Edit") {
                            showEditSheet = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(.waveBackground)
                        .fontWeight(.semibold)
                        .waveAccentButton(cornerRadius: 12)

                        Button("Delete") {
                            showDeleteConfirmation = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(LinearGradient.waveCardGradient)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.waveAccent.opacity(0.6), lineWidth: 1)
                        )
                        .foregroundColor(.waveAccent)
                        .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 2)
                    }
                    .padding()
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
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .sheet(isPresented: $showEditSheet) {
                EditSessionView(viewModel: viewModel, session: session) {
                    dismiss()
                }
            }
            .alert("Delete Session?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    viewModel.deleteSession(session)
                    dismiss()
                }
            } message: {
                Text("This cannot be undone.")
            }
        }
    }
}
