//
//  AddPlanView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//
import SwiftUI

struct AddPlanView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSpotId: UUID?
    @State private var planDate = Date()
    @State private var plannedTime = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Spot", selection: $selectedSpotId) {
                        Text("Select spot").tag(nil as UUID?)
                        ForEach(viewModel.spots) { s in
                            Text(s.name).tag(s.id as UUID?)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)

                    DatePicker("Date", selection: $planDate, displayedComponents: .date)
                        .tint(.waveAccent)

                    TextField("Time (e.g. 06:00 or Dawn)", text: $plannedTime)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                } header: {
                    Text("Plan").foregroundColor(.waveAccent)
                }

                Section {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                } header: {
                    Text("Notes").foregroundColor(.waveAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .background(
                ZStack {
                    LinearGradient.waveBackground
                    RadialGradient.waveGlow
                }
            )
            .navigationTitle("Add Plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.waveAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                    .fontWeight(.semibold)
                    .disabled(selectedSpotId == nil)
                }
            }
            .onAppear {
                selectedSpotId = viewModel.spots.first?.id
            }
        }
    }

    private func save() {
        guard let spotId = selectedSpotId, let spot = viewModel.spot(for: spotId) else { return }
        viewModel.addPlan(
            spotId: spotId,
            spotName: spot.name,
            date: planDate,
            plannedTime: plannedTime.isEmpty ? nil : plannedTime,
            notes: notes.isEmpty ? nil : notes
        )
    }
}
