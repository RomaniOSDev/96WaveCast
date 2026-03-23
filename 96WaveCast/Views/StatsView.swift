//
//  StatsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var viewModel: WaveCastViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Stats grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatCard(
                        title: "Total Sessions",
                        value: "\(viewModel.totalSessions)",
                        icon: "figure.surfing",
                        color: .waveAccent
                    )
                    StatCard(
                        title: "Total Waves",
                        value: "\(viewModel.totalWaves)",
                        icon: "water.waves",
                        color: .waveAccent
                    )
                    StatCard(
                        title: "Avg Height",
                        value: String(format: "%.1f m", viewModel.averageWaveHeight),
                        icon: "ruler",
                        color: .waveAccent
                    )
                    StatCard(
                        title: "Best Session",
                        value: "\(viewModel.bestSession?.wavesCaught ?? 0) waves",
                        icon: "trophy.fill",
                        color: .waveAccent
                    )
                }
                .padding(.horizontal)

                // Chart
                if !viewModel.sessionsByMonth.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sessions by Month")
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(viewModel.sessionsByMonth, id: \.month) { item in
                            BarMark(
                                x: .value("Month", item.month.waveCastMonthYear()),
                                y: .value("Sessions", item.count)
                            )
                            .foregroundStyle(LinearGradient.waveAccentGradient)
                        }
                        .frame(height: 200)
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
                        .padding(.horizontal)
                    }
                }

                // Quality distribution
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quality Distribution")
                        .foregroundColor(.waveAccent)
                        .font(.headline)
                        .padding(.horizontal)

                    HStack(spacing: 0) {
                        ForEach(WaveQuality.allCases, id: \.self) { quality in
                            let count = viewModel.sessionsByQuality[quality] ?? 0
                            let pct = viewModel.totalSessions > 0
                                ? Double(count) / Double(viewModel.totalSessions) * 100
                                : 0.0

                            VStack(spacing: 4) {
                                Text("\(Int(pct))%")
                                    .foregroundColor(.white)
                                    .font(.headline)
                                Text(quality.description)
                                    .foregroundColor(quality.color)
                                    .font(.caption2)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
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
                    .padding(.horizontal)
                }

                // Top spots
                if !viewModel.topSpots.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Top Spots")
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            ForEach(viewModel.topSpots.prefix(5)) { spot in
                                HStack {
                                    Text(spot.name)
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text("\(spot.sessionCount) sessions")
                                        .foregroundColor(.waveAccent)
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)

                                if spot.id != viewModel.topSpots.prefix(5).last?.id {
                                    Divider()
                                        .background(Color.waveGray.opacity(0.5))
                                }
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
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .background(
            ZStack {
                LinearGradient.waveBackground
                RadialGradient.waveGlow
            }
        )
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
        }
    }
}
