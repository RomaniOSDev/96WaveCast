//
//  AnalyticsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @ObservedObject var viewModel: WaveCastViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Best Time to Surf")
                    .foregroundColor(.waveAccent)
                    .font(.headline)
                    .padding(.horizontal)

                HStack(spacing: 12) {
                    analyticsCard("Best time", viewModel.bestTimeOfDay, icon: "sun.max")
                    analyticsCard("Best day", viewModel.bestWeekday, icon: "calendar")
                }
                .padding(.horizontal)

                if !viewModel.sessionsByHour.allSatisfy({ $0.count == 0 }) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sessions by Hour")
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                            .padding(.horizontal)

                        Chart(viewModel.sessionsByHour, id: \.hour) { item in
                            BarMark(
                                x: .value("Hour", "\(item.hour)h"),
                                y: .value("Sessions", item.count)
                            )
                            .foregroundStyle(LinearGradient.waveAccentGradient)
                        }
                        .frame(height: 180)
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

                let weekdayNames = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sessions by Weekday")
                        .foregroundColor(.waveAccent)
                        .font(.headline)
                        .padding(.horizontal)

                    Chart(viewModel.sessionsByWeekday, id: \.weekday) { item in
                        BarMark(
                            x: .value("Day", weekdayNames[item.weekday]),
                            y: .value("Sessions", item.count)
                        )
                        .foregroundStyle(LinearGradient.waveAccentGradient)
                    }
                    .frame(height: 180)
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

                VStack(alignment: .leading, spacing: 8) {
                    Text("Sessions by Season")
                        .foregroundColor(.waveAccent)
                        .font(.headline)
                        .padding(.horizontal)

                    Chart(viewModel.sessionsBySeason, id: \.season) { item in
                        BarMark(
                            x: .value("Season", item.season),
                            y: .value("Sessions", item.count)
                        )
                        .foregroundStyle(LinearGradient.waveAccentGradient)
                    }
                    .frame(height: 180)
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
            .padding(.vertical)
        }
        .background(
            ZStack {
                LinearGradient.waveBackground
                RadialGradient.waveGlow
            }
        )
        .navigationTitle("Analytics")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
    }

    private func analyticsCard(_ title: String, _ value: String, icon: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.waveAccent)
                .font(.title2)
            Text(value)
                .foregroundColor(.white)
                .font(.headline)
            Text(title)
                .foregroundColor(.waveGray)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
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
