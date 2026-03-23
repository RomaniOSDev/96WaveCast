//
//  MoreView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct MoreView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var showPlans = false
    @State private var showDesiredConditions = false
    @State private var showBoards = false
    @State private var showAchievements = false
    @State private var showAnalytics = false
    @State private var showJournal = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape.fill")
                            .foregroundColor(.white)
                    }
                    NavigationLink {
                        SurfPlansView(viewModel: viewModel)
                    } label: {
                        Label("Surf Plans", systemImage: "calendar.badge.clock")
                            .foregroundColor(.white)
                    }
                    NavigationLink {
                        DesiredConditionsView(viewModel: viewModel)
                    } label: {
                        Label("Desired Conditions", systemImage: "bell.badge")
                            .foregroundColor(.white)
                    }
                    NavigationLink {
                        BoardsView(viewModel: viewModel)
                    } label: {
                        Label("Boards", systemImage: "surfboard")
                            .foregroundColor(.white)
                    }
                } header: {
                    Text("Settings").foregroundColor(.waveAccent)
                }

                Section {
                    NavigationLink {
                        AchievementsView(viewModel: viewModel)
                    } label: {
                        Label("Achievements", systemImage: "trophy.fill")
                            .foregroundColor(.white)
                    }
                    NavigationLink {
                        AnalyticsView(viewModel: viewModel)
                    } label: {
                        Label("Analytics", systemImage: "chart.xyaxis.line")
                            .foregroundColor(.white)
                    }
                    NavigationLink {
                        JournalView(viewModel: viewModel)
                    } label: {
                        Label("Journal", systemImage: "book.closed")
                            .foregroundColor(.white)
                    }
                } header: {
                    Text("Insights").foregroundColor(.waveAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .background(
                ZStack {
                    LinearGradient.waveBackground
                    RadialGradient.waveGlow
                }
            )
            .navigationTitle("More")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
        }
    }
}
