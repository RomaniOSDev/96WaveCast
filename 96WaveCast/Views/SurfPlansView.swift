//
//  SurfPlansView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct SurfPlansView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var showAddPlan = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !viewModel.todayPlans.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Today")
                            .foregroundColor(.waveAccent)
                            .font(.headline)
                        ForEach(viewModel.todayPlans) { plan in
                            PlanCard(plan: plan) {
                                viewModel.deletePlan(plan)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Upcoming")
                        .foregroundColor(.waveAccent)
                        .font(.headline)
                    if viewModel.upcomingPlans.isEmpty {
                        Text("No upcoming plans")
                            .foregroundColor(.waveGray)
                            .padding()
                    } else {
                        ForEach(viewModel.upcomingPlans.prefix(10)) { plan in
                            PlanCard(plan: plan) {
                                viewModel.deletePlan(plan)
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
        .navigationTitle("Surf Plans")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddPlan = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.waveAccent)
                }
            }
        }
        .sheet(isPresented: $showAddPlan) {
            AddPlanView(viewModel: viewModel)
        }
    }
}

struct PlanCard: View {
    let plan: SurfPlan
    var onDelete: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(plan.spotName)
                    .foregroundColor(.white)
                    .font(.headline)
                Text(plan.date.waveCastShortDate())
                    .foregroundColor(.waveGray)
                    .font(.caption)
                if let time = plan.plannedTime, !time.isEmpty {
                    Text(time)
                        .foregroundColor(.waveAccent)
                        .font(.caption2)
                }
                if let notes = plan.notes, !notes.isEmpty {
                    Text(notes)
                        .foregroundColor(.waveGray)
                        .font(.caption2)
                        .lineLimit(2)
                }
            }
            Spacer()
            Button(role: .destructive) {
                onDelete()
            } label: {
                Image(systemName: "trash")
            }
        }
        .waveCardCompact(cornerRadius: 14, padding: 16)
    }
}
