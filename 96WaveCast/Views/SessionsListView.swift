//
//  SessionsListView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SessionsListView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var selectedSession: SurfSession?
    @State private var showAddSession = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "All", isSelected: viewModel.selectedQualityFilter == nil && viewModel.selectedWindFilter == nil) {
                                viewModel.selectedQualityFilter = nil
                                viewModel.selectedWindFilter = nil
                            }
                            FilterChip(title: "Epic", isSelected: viewModel.selectedQualityFilter == .epic) {
                                viewModel.selectedQualityFilter = .epic
                            }
                            FilterChip(title: "Good", isSelected: viewModel.selectedQualityFilter == .good) {
                                viewModel.selectedQualityFilter = .good
                            }
                            FilterChip(title: "Offshore", isSelected: viewModel.selectedWindFilter == .offshore) {
                                viewModel.selectedWindFilter = (viewModel.selectedWindFilter == .offshore) ? nil : .offshore
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)

                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.filteredSessions) { session in
                            SessionCard(session: session)
                                .onTapGesture {
                                    selectedSession = session
                                }
                                .contextMenu {
                                    Button(role: .destructive) {
                                        viewModel.deleteSession(session)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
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
            .navigationTitle("Sessions")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddSession = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.waveAccent)
                    }
                }
            }
            .sheet(item: $selectedSession) { session in
                SessionDetailView(viewModel: viewModel, session: session)
            }
            .sheet(isPresented: $showAddSession) {
                AddSessionView(viewModel: viewModel)
            }
        }
    }
}

struct SessionCard: View {
    let session: SurfSession

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.date.waveCastShortDate())
                        .foregroundColor(.white)
                        .font(.headline)
                    Text(session.spotName)
                        .foregroundColor(.waveAccent)
                        .font(.subheadline)
                }
                Spacer()
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= session.quality.rawValue ? "star.fill" : "star")
                            .foregroundColor(.waveAccent)
                            .font(.caption)
                    }
                }
            }

            HStack {
                VStack {
                    Image(systemName: "water.waves")
                        .foregroundColor(.waveAccent)
                    Text(String(format: "%.1f m", session.waveHeight))
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Image(systemName: session.windDirection.icon)
                        .foregroundColor(.waveAccent)
                    Text(String(session.windDirection.rawValue.prefix(3)))
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Image(systemName: "thermometer")
                        .foregroundColor(.waveAccent)
                    Text("\(session.waterTemperature)°C")
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)

                VStack {
                    Image(systemName: "figure.surfing")
                        .foregroundColor(.waveAccent)
                    Text("\(session.wavesCaught)")
                        .foregroundColor(.white)
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)
            }

            HStack {
                Label("\(session.sessionDuration) min", systemImage: "clock")
                    .foregroundColor(.waveGray)
                    .font(.caption2)
                Spacer()
                if let board = session.boardUsed {
                    Label(board, systemImage: "surfboard")
                        .foregroundColor(.waveGray)
                        .font(.caption2)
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
                .stroke(session.quality.color.opacity(0.4), lineWidth: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.waveCardHighlight, lineWidth: 0.5)
                .blendMode(.overlay)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 3)
    }
}
