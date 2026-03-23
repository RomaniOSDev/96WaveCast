//
//  ContentView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WaveCastViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            SessionsListView(viewModel: viewModel)
                .tabItem {
                    Label("Sessions", systemImage: "list.bullet")
                }
                .tag(1)

            SpotsView(viewModel: viewModel)
                .tabItem {
                    Label("Spots", systemImage: "mappin.and.ellipse")
                }
                .tag(2)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar.fill")
                }
                .tag(3)

            MoreView(viewModel: viewModel)
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle.fill")
                }
                .tag(4)
        }
        .preferredColorScheme(.dark)
        .tint(.waveAccent)
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
    }
}

#Preview {
    ContentView()
}
