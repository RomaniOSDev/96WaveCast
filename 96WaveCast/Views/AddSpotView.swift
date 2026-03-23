//
//  AddSpotView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct AddSpotView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    var onCreated: ((SurfSpot) -> Void)?
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var location = ""
    @State private var notes = ""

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
            .navigationTitle("New Spot")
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
                        guard !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        let created = viewModel.addSpot(
                            name: name.trimmingCharacters(in: .whitespaces),
                            location: location.trimmingCharacters(in: .whitespaces),
                            notes: notes.isEmpty ? nil : notes
                        )
                        onCreated?(created)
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
