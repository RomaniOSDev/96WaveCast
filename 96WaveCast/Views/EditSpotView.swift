//
//  EditSpotView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct EditSpotView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    let spot: SurfSpot
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var location: String
    @State private var notes: String
    @State private var isFavorite: Bool

    init(viewModel: WaveCastViewModel, spot: SurfSpot, onSave: @escaping () -> Void) {
        self.viewModel = viewModel
        self.spot = spot
        self.onSave = onSave
        _name = State(initialValue: spot.name)
        _location = State(initialValue: spot.location)
        _notes = State(initialValue: spot.notes ?? "")
        _isFavorite = State(initialValue: spot.isFavorite)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                    TextField("Location", text: $location)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                    Toggle("Favorite", isOn: $isFavorite)
                        .tint(.waveAccent)
                } header: {
                    Text("Spot").foregroundColor(.waveAccent)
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
            .navigationTitle("Edit Spot")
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
                        var updated = spot
                        updated.name = name.trimmingCharacters(in: .whitespaces)
                        updated.location = location.trimmingCharacters(in: .whitespaces)
                        updated.notes = notes.isEmpty ? nil : notes
                        updated.isFavorite = isFavorite
                        viewModel.updateSpot(updated)
                        onSave()
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                    .fontWeight(.semibold)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
