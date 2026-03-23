//
//  DesiredConditionsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct DesiredConditionsView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var minWave: Double
    @State private var maxWave: Double
    @State private var minTemp: Int
    @State private var maxTemp: Int
    @State private var windDirections: Set<WindDirection>
    @State private var selectedSpots: Set<UUID>
    @State private var notificationsEnabled: Bool

    init(viewModel: WaveCastViewModel) {
        self.viewModel = viewModel
        let dc = viewModel.desiredConditions
        _minWave = State(initialValue: dc.minWaveHeight)
        _maxWave = State(initialValue: dc.maxWaveHeight)
        _minTemp = State(initialValue: dc.minWaterTemp)
        _maxTemp = State(initialValue: dc.maxWaterTemp)
        _windDirections = State(initialValue: Set(dc.preferredWindDirections))
        _selectedSpots = State(initialValue: Set(dc.preferredSpots))
        _notificationsEnabled = State(initialValue: dc.notificationsEnabled)
    }

    var body: some View {
        Form {
            Section {
                Text("When API is available, you'll get notified when conditions match. Configure your preferences below.")
                    .foregroundColor(.waveGray)
                    .font(.caption)
                Toggle("Enable notifications (when API available)", isOn: $notificationsEnabled)
                    .tint(.waveAccent)
            } header: {
                Text("Info").foregroundColor(.waveAccent)
            }

            Section {
                HStack {
                    Text("Min waves")
                    Spacer()
                    Picker("", selection: $minWave) {
                        ForEach(Array(stride(from: 0.5, through: 4.0, by: 0.5)), id: \.self) { h in
                            Text(String(format: "%.1f m", h)).tag(h)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                }
                HStack {
                    Text("Max waves")
                    Spacer()
                    Picker("", selection: $maxWave) {
                        ForEach(Array(stride(from: 0.5, through: 6.0, by: 0.5)), id: \.self) { h in
                            Text(String(format: "%.1f m", h)).tag(h)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                }
                VStack(alignment: .leading) {
                    Text("Water temp: \(minTemp)–\(maxTemp)°C")
                        .foregroundColor(.white)
                    HStack {
                        Picker("Min", selection: $minTemp) {
                            ForEach(0...30, id: \.self) { Text("\($0)").tag($0) }
                        }
                        .pickerStyle(.menu)
                        Picker("Max", selection: $maxTemp) {
                            ForEach(0...30, id: \.self) { Text("\($0)").tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                }
            } header: {
                Text("Conditions").foregroundColor(.waveAccent)
            }

            Section {
                ForEach(WindDirection.allCases, id: \.self) { w in
                    Toggle(w.rawValue, isOn: Binding(
                        get: { windDirections.contains(w) },
                        set: { if $0 { windDirections.insert(w) } else { windDirections.remove(w) } }
                    ))
                    .tint(.waveAccent)
                }
            } header: {
                Text("Preferred Wind").foregroundColor(.waveAccent)
            }

            Section {
                ForEach(viewModel.spots) { spot in
                    Toggle(spot.name, isOn: Binding(
                        get: { selectedSpots.contains(spot.id) },
                        set: { if $0 { selectedSpots.insert(spot.id) } else { selectedSpots.remove(spot.id) } }
                    ))
                    .tint(.waveAccent)
                }
            } header: {
                Text("Spots (empty = any)").foregroundColor(.waveAccent)
            }
        }
        .scrollContentBackground(.hidden)
        .background(
            ZStack {
                LinearGradient.waveBackground
                RadialGradient.waveGlow
            }
        )
        .foregroundColor(.white)
        .navigationTitle("Desired Conditions")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save()
                }
                .foregroundColor(.waveAccent)
                .fontWeight(.semibold)
            }
        }
    }

    private func save() {
        viewModel.updateDesiredConditions(DesiredConditions(
            minWaveHeight: minWave,
            maxWaveHeight: maxWave,
            preferredWindDirections: Array(windDirections),
            minWaterTemp: minTemp,
            maxWaterTemp: maxTemp,
            preferredSpots: Array(selectedSpots),
            notificationsEnabled: notificationsEnabled
        ))
    }
}
