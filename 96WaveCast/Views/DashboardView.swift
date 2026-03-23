//
//  DashboardView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct DashboardView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var showAddSession = false
    @State private var quickWaveHeight: Double = 1.5
    @State private var quickWind: WindDirection = .offshore
    @State private var quickQuality: WaveQuality = .good

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 18 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("WaveCast")
                        .foregroundColor(.waveAccent)
                        .font(.largeTitle)
                        .bold()

                    Text("\(greeting), \(viewModel.totalSessions) sessions logged")
                        .foregroundColor(.waveGray)
                        .font(.subheadline)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // Streak & Conditions match
                HStack(spacing: 12) {
                    if viewModel.currentStreak > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.waveAccent)
                            Text("\(viewModel.currentStreak) day streak")
                                .foregroundColor(.white)
                                .font(.caption)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.waveCard)
                        .cornerRadius(8)
                    }
                    if viewModel.lastSessionMatchesDesiredConditions {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.waveAccent)
                            Text("Last session matched conditions")
                                .foregroundColor(.white)
                                .font(.caption)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.waveCard)
                        .cornerRadius(8)
                    }
                }
                .padding(.horizontal)

                // Today's plans
                if !viewModel.todayPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Today's Plans")
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                            .padding(.horizontal)
                        ForEach(viewModel.todayPlans.prefix(3)) { plan in
                            HStack {
                                Image(systemName: "calendar.badge.clock")
                                    .foregroundColor(.waveAccent)
                                Text(plan.spotName)
                                    .foregroundColor(.white)
                                if let time = plan.plannedTime {
                                    Text(time)
                                        .foregroundColor(.waveGray)
                                        .font(.caption)
                                }
                                Spacer()
                            }
                            .padding()
                            .background(Color.waveCard)
                            .cornerRadius(8)
                        }
                        .padding(.horizontal)
                    }
                }

                // Last session card
                if let last = viewModel.lastSession {
                    lastSessionCard(last)
                        .padding(.horizontal)
                }

                // Achievements summary
                let unlockedCount = viewModel.allAchievements.filter { $0.isUnlocked }.count
                let totalAchievements = viewModel.allAchievements.count
                if totalAchievements > 0 {
                    HStack {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(.waveAccent)
                        Text("\(unlockedCount)/\(totalAchievements) achievements")
                            .foregroundColor(.waveGray)
                            .font(.caption)
                        Spacer()
                    }
                    .padding(.horizontal)
                }

                // Stats
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        StatCard(title: "Total Sessions", value: "\(viewModel.totalSessions)", icon: "figure.surfing", color: .waveAccent)
                        StatCard(title: "Total Waves", value: "\(viewModel.totalWaves)", icon: "water.waves", color: .waveAccent)
                        StatCard(title: "Avg Height", value: String(format: "%.1f m", viewModel.averageWaveHeight), icon: "ruler", color: .waveAccent)
                        StatCard(title: "Favorite Spot", value: viewModel.favoriteSpot ?? "—", icon: "mappin", color: .waveAccent)
                    }
                    .padding(.horizontal)
                }
                .frame(height: 120)

                // Quick add
                quickAddSection
                    .padding(.horizontal)

                Spacer(minLength: 80)
            }
        }
        .background(Color.waveBackground)
        .safeAreaInset(edge: .bottom) {
            Button {
                showAddSession = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(Color.waveAccent)
            }
            .frame(maxWidth: .infinity)
        }
        .sheet(isPresented: $showAddSession) {
            AddSessionView(viewModel: viewModel)
        }
    }

    @ViewBuilder
    private func lastSessionCard(_ session: SurfSession) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Last Session")
                    .foregroundColor(.waveAccent)
                    .font(.headline)
                Spacer()
                Text(session.date.waveCastFormatted())
                    .foregroundColor(.white)
                    .font(.subheadline)
            }

            HStack {
                VStack {
                    Image(systemName: "water.waves")
                        .foregroundColor(.waveAccent)
                        .font(.title)
                    Text(String(format: "%.1f m", session.waveHeight))
                        .foregroundColor(.white)
                        .font(.title3)
                        .bold()
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Image(systemName: session.windDirection.icon)
                        .foregroundColor(.waveAccent)
                        .font(.title)
                    Text(session.windDirection.rawValue)
                        .foregroundColor(.white)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(session.quality.color)
                        .font(.title)
                    Text(session.quality.description)
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)
            }

            HStack {
                Label("\(session.wavesCaught) waves", systemImage: "figure.surfing")
                    .foregroundColor(.waveAccent)
                    .font(.caption)
                Spacer()
                Label("\(session.sessionDuration) min", systemImage: "clock")
                    .foregroundColor(.waveAccent)
                    .font(.caption)
            }
        }
        .padding()
        .background(Color.waveCard)
        .cornerRadius(12)
    }

    private var quickAddSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Log")
                .foregroundColor(.waveAccent)
                .font(.headline)

            HStack {
                VStack {
                    Text("Waves")
                        .foregroundColor(.waveGray)
                        .font(.caption)
                    Picker("", selection: $quickWaveHeight) {
                        ForEach(Array(stride(from: 0.5, through: 4.0, by: 0.5)), id: \.self) { h in
                            Text(String(format: "%.1f m", h)).tag(h)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Text("Wind")
                        .foregroundColor(.waveGray)
                        .font(.caption)
                    Picker("", selection: $quickWind) {
                        ForEach(WindDirection.allCases, id: \.self) { w in
                            Text(w.shortLabel).tag(w)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Text("Quality")
                        .foregroundColor(.waveGray)
                        .font(.caption)
                    Picker("", selection: $quickQuality) {
                        ForEach(WaveQuality.allCases, id: \.self) { q in
                            Text(q.description).tag(q)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                }
                .frame(maxWidth: .infinity)
            }
            .foregroundColor(.white)

            Button("Log Session") {
                viewModel.quickAddSession(waveHeight: quickWaveHeight, windDirection: quickWind, quality: quickQuality)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.waveAccent)
            .foregroundColor(.waveBackground)
            .cornerRadius(10)
            .fontWeight(.semibold)
        }
        .padding()
        .background(Color.waveCard)
        .cornerRadius(12)
    }
}
