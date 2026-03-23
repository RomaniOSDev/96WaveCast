//
//  HomeView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct HomeView: View {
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
        ZStack {
            LinearGradient.waveBackground
                .ignoresSafeArea()
            RadialGradient.waveGlow
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 32) {
                    // Hero
                    VStack(spacing: 8) {
                        Text(greeting)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.waveGray)

                        Text("WaveCast")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(.top, 24)
                    .frame(maxWidth: .infinity)

                    // Stats row — minimal
                    HStack(spacing: 24) {
                        StatPill(value: "\(viewModel.totalSessions)", label: "sessions")
                        StatPill(value: "\(viewModel.totalWaves)", label: "waves")
                        if viewModel.currentStreak > 0 {
                            StatPill(value: "\(viewModel.currentStreak)", label: "day streak", icon: "flame.fill")
                        }
                    }
                    .padding(.vertical, 8)

                    // Last session — compact card
                    if let last = viewModel.lastSession {
                        LastSessionCompact(session: last, matchesConditions: viewModel.sessionMatchesDesiredConditions(last))
                            .padding(.horizontal, 20)
                    } else {
                        EmptyStateCard()
                            .padding(.horizontal, 20)
                    }

                    // Today's plan — single line
                    if let plan = viewModel.todayPlans.first {
                        PlanPill(plan: plan)
                            .padding(.horizontal, 20)
                    }

                    // Quick log — minimal
                    QuickLogCompact(
                        waveHeight: $quickWaveHeight,
                        wind: $quickWind,
                        quality: $quickQuality,
                        onLog: {
                            viewModel.quickAddSession(waveHeight: quickWaveHeight, windDirection: quickWind, quality: quickQuality)
                        }
                    )
                    .padding(.horizontal, 20)

                    Spacer(minLength: 100)
                }
            }

            // Floating add
            VStack {
                Spacer()
                Button {
                    showAddSession = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.waveBackground)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(LinearGradient.waveAccentButton)
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.4), radius: 12, x: 0, y: 4)
                        .shadow(color: Color.waveAccent.opacity(0.4), radius: 16, x: 0, y: 0)
                }
                .padding(.bottom, 24)
            }
            .allowsHitTesting(true)
        }
        .sheet(isPresented: $showAddSession) {
            AddSessionView(viewModel: viewModel)
        }
    }
}

// MARK: - Stat Pill
private struct StatPill: View {
    let value: String
    let label: String
    var icon: String? = nil

    var body: some View {
        VStack(spacing: 4) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(LinearGradient.waveAccentGradient)
            }
            Text(value)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            Text(label)
                .font(.caption2)
                .foregroundColor(.waveGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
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

// MARK: - Last Session Compact
private struct LastSessionCompact: View {
    let session: SurfSession
    let matchesConditions: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Last session")
                    .font(.caption)
                    .foregroundColor(.waveGray)
                Spacer()
                Text(session.date.waveCastShortDate())
                    .font(.caption2)
                    .foregroundColor(.waveGray.opacity(0.8))
            }

            HStack(spacing: 20) {
                MiniMetric(icon: "water.waves", value: String(format: "%.1fm", session.waveHeight))
                MiniMetric(icon: session.windDirection.icon, value: String(session.windDirection.rawValue.prefix(3)))
                MiniMetric(icon: "star.fill", value: session.quality.description)
            }
            .frame(maxWidth: .infinity)

            HStack {
                Text("\(session.spotName)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                Spacer()
                if matchesConditions {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.waveAccent.opacity(0.9))
                }
            }
        }
        .waveCard(cornerRadius: 16, padding: 20)
    }
}

private struct MiniMetric: View {
    let icon: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.waveAccent.opacity(0.9))
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Empty State
private struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "water.waves")
                .font(.system(size: 32))
                .foregroundColor(.waveAccent.opacity(0.5))
            Text("No sessions yet")
                .font(.subheadline)
                .foregroundColor(.waveGray)
            Text("Log your first session below")
                .font(.caption)
                .foregroundColor(.waveGray.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient.waveCardGradient.opacity(0.8))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.waveCardHighlight, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 3)
    }
}

// MARK: - Plan Pill
private struct PlanPill: View {
    let plan: SurfPlan

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 14))
                .foregroundColor(.waveAccent)
            Text("Today: \(plan.spotName)")
                .font(.subheadline)
                .foregroundColor(.white)
            if let time = plan.plannedTime {
                Text(time)
                    .font(.caption)
                    .foregroundColor(.waveGray)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .waveCardCompact(cornerRadius: 12, padding: 0)
    }
}

// MARK: - Quick Log Compact
private struct QuickLogCompact: View {
    @Binding var waveHeight: Double
    @Binding var wind: WindDirection
    @Binding var quality: WaveQuality
    var onLog: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Quick log")
                .font(.caption)
                .foregroundColor(.waveGray)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 12) {
                Picker("", selection: $waveHeight) {
                    ForEach(Array(stride(from: 0.5, through: 4.0, by: 0.5)), id: \.self) { h in
                        Text(String(format: "%.1f", h)).tag(h)
                    }
                }
                .pickerStyle(.menu)
                .tint(.waveAccent)
                .labelsHidden()

                Picker("", selection: $wind) {
                    ForEach(WindDirection.allCases, id: \.self) { Text($0.shortLabel).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(.waveAccent)
                .labelsHidden()

                Picker("", selection: $quality) {
                    ForEach(WaveQuality.allCases, id: \.self) { Text($0.description).tag($0) }
                }
                .pickerStyle(.menu)
                .tint(.waveAccent)
                .labelsHidden()
            }
            .waveCardCompact(cornerRadius: 12, padding: 12)

            Button(action: onLog) {
                Text("Log session")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.waveBackground)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .waveAccentButton(cornerRadius: 12)
            }
            .buttonStyle(.plain)
        }
    }
}
