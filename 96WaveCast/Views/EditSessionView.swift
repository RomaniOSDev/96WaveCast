//
//  EditSessionView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct EditSessionView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    let session: SurfSession
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var waveHeight: Double
    @State private var wavePeriod: Int?
    @State private var swellDirection: SwellDirection
    @State private var windDirection: WindDirection
    @State private var windSpeed: Int?
    @State private var waterTemp: Int
    @State private var airTemp: Int
    @State private var tide: String?
    @State private var duration: Int
    @State private var wavesCaught: Int
    @State private var quality: WaveQuality
    @State private var crowdLevel: Int?
    @State private var board: String
    @State private var wetsuit: String
    @State private var notes: String
    @State private var bestWave: String

    init(viewModel: WaveCastViewModel, session: SurfSession, onSave: @escaping () -> Void) {
        self.viewModel = viewModel
        self.session = session
        self.onSave = onSave
        _waveHeight = State(initialValue: session.waveHeight)
        _wavePeriod = State(initialValue: session.wavePeriod)
        _swellDirection = State(initialValue: session.swellDirection)
        _windDirection = State(initialValue: session.windDirection)
        _windSpeed = State(initialValue: session.windSpeed)
        _waterTemp = State(initialValue: session.waterTemperature)
        _airTemp = State(initialValue: session.airTemperature)
        _tide = State(initialValue: session.tide)
        _duration = State(initialValue: session.sessionDuration)
        _wavesCaught = State(initialValue: session.wavesCaught)
        _quality = State(initialValue: session.quality)
        _crowdLevel = State(initialValue: session.crowdLevel)
        _board = State(initialValue: session.boardUsed ?? "")
        _wetsuit = State(initialValue: session.wetsuitThickness ?? "")
        _notes = State(initialValue: session.notes ?? "")
        _bestWave = State(initialValue: session.bestWaveDescription ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    formSection("Conditions") {
                        formRow("Wave height") {
                            Picker("", selection: $waveHeight) {
                                ForEach(Array(stride(from: 0.5, through: 6.0, by: 0.5)), id: \.self) { h in
                                    Text(String(format: "%.1f m", h)).tag(h)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Wave period") {
                            Picker("", selection: $wavePeriod) {
                                Text("—").tag(nil as Int?)
                                ForEach(5...20, id: \.self) { p in
                                    Text("\(p) sec").tag(p as Int?)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        Picker("Swell", selection: $swellDirection) {
                            ForEach(SwellDirection.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        Picker("Wind", selection: $windDirection) {
                            ForEach(WindDirection.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        formRow("Wind speed") {
                            Picker("", selection: $windSpeed) {
                                Text("—").tag(nil as Int?)
                                ForEach(0...50, id: \.self) { Text("\($0) kts").tag($0 as Int?) }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Water temp") {
                            Picker("", selection: $waterTemp) {
                                ForEach(0...30, id: \.self) { Text("\($0)°C").tag($0) }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Air temp") {
                            Picker("", selection: $airTemp) {
                                ForEach(0...40, id: \.self) { Text("\($0)°C").tag($0) }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        Picker("Tide", selection: $tide) {
                            Text("—").tag(nil as String?)
                            Text("High").tag("High" as String?)
                            Text("Low").tag("Low" as String?)
                            Text("Medium").tag("Medium" as String?)
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                    }

                    formSection("Session") {
                        formRow("Duration") {
                            Picker("", selection: $duration) {
                                ForEach(Array(stride(from: 15, through: 240, by: 15)), id: \.self) {
                                    Text("\($0) min").tag($0)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Waves caught") {
                            Picker("", selection: $wavesCaught) {
                                ForEach(0...100, id: \.self) { Text("\($0)").tag($0) }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        Picker("Quality", selection: $quality) {
                            ForEach(WaveQuality.allCases, id: \.self) { Text($0.description).tag($0) }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        Picker("Crowd", selection: $crowdLevel) {
                            Text("—").tag(nil as Int?)
                            ForEach(1...5, id: \.self) { Text("\($0)/5").tag($0 as Int?) }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                    }

                    formSection("Equipment") {
                        TextField("Board", text: $board)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
                        TextField("Wetsuit", text: $wetsuit)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
                    }

                    formSection("Notes") {
                        TextEditor(text: $notes)
                            .frame(height: 80)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
                            .scrollContentBackground(.hidden)
                        TextField("Best wave", text: $bestWave)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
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
            .navigationTitle("Edit Session")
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
                        onSave()
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private func formSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(.waveAccent)
                .font(.headline)
            VStack(spacing: 12) { content() }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(LinearGradient.waveCardGradient)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.waveCardHighlight, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 3)
        }
        .foregroundColor(.white)
        .padding(.horizontal)
        .padding(.bottom, 16)
    }

    private func formRow<Content: View>(_ label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(label)
            Spacer()
            content()
        }
    }

    private func save() {
        var updated = session
        updated.waveHeight = waveHeight
        updated.wavePeriod = wavePeriod
        updated.swellDirection = swellDirection
        updated.windDirection = windDirection
        updated.windSpeed = windSpeed
        updated.waterTemperature = waterTemp
        updated.airTemperature = airTemp
        updated.tide = tide
        updated.sessionDuration = duration
        updated.wavesCaught = wavesCaught
        updated.quality = quality
        updated.crowdLevel = crowdLevel
        updated.boardUsed = board.isEmpty ? nil : board
        updated.wetsuitThickness = wetsuit.isEmpty ? nil : wetsuit
        updated.notes = notes.isEmpty ? nil : notes
        updated.bestWaveDescription = bestWave.isEmpty ? nil : bestWave
        viewModel.updateSession(updated)
    }
}
