//
//  JournalView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct JournalView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var selectedSession: SurfSession?

    private var sessionsByDate: [(date: Date, sessions: [SurfSession])] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: viewModel.filteredSessions) { cal.startOfDay(for: $0.date) }
        return grouped.map { (date: $0.key, sessions: $0.value) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                ForEach(sessionsByDate, id: \.date) { group in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(group.date.waveCastShortDate())
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(group.sessions) { session in
                            SessionCard(session: session)
                                .onTapGesture {
                                    selectedSession = session
                                }
                                .padding(.horizontal)
                        }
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
        .navigationTitle("Journal")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
        .sheet(item: $selectedSession) { session in
            SessionDetailView(viewModel: viewModel, session: session)
        }
    }
}
