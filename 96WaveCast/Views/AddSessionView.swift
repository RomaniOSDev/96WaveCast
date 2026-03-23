//
//  AddSessionView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct AddSessionView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedSpotId: UUID?
    @State private var waveHeight: Double = 1.5
    @State private var wavePeriod: Int? = 12
    @State private var swellDirection: SwellDirection = .west
    @State private var windDirection: WindDirection = .offshore
    @State private var windSpeed: Int? = nil
    @State private var waterTemp: Int = 20
    @State private var airTemp: Int = 22
    @State private var tide: String? = nil
    @State private var duration: Int = 60
    @State private var wavesCaught: Int = 10
    @State private var quality: WaveQuality = .good
    @State private var crowdLevel: Int? = nil
    @State private var board = ""
    @State private var wetsuit = ""
    @State private var selectedBoardId: UUID?
    @State private var startTime: Date = Date()
    @State private var useStartTime = false
    @State private var moonPhase: MoonPhase?
    @State private var notes = ""
    @State private var bestWave = ""
    @State private var showNewSpotSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    formSection("Spot") {
                        if !viewModel.spots.isEmpty {
                            Picker("Spot", selection: $selectedSpotId) {
                                Text("Select spot").tag(nil as UUID?)
                                ForEach(viewModel.spots) { s in
                                    Text(s.name).tag(s.id as UUID?)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        Button("New Spot") {
                            showNewSpotSheet = true
                        }
                        .foregroundColor(.waveAccent)
                    }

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
                        Picker("Swell direction", selection: $swellDirection) {
                            ForEach(SwellDirection.allCases, id: \.self) { d in
                                Text(d.rawValue).tag(d)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        Picker("Wind direction", selection: $windDirection) {
                            ForEach(WindDirection.allCases, id: \.self) { w in
                                Text(w.rawValue).tag(w)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        formRow("Wind speed") {
                            Picker("", selection: $windSpeed) {
                                Text("—").tag(nil as Int?)
                                ForEach(0...50, id: \.self) { s in
                                    Text("\(s) kts").tag(s as Int?)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Water temp") {
                            Picker("", selection: $waterTemp) {
                                ForEach(0...30, id: \.self) { t in
                                    Text("\(t)°C").tag(t)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Air temp") {
                            Picker("", selection: $airTemp) {
                                ForEach(0...40, id: \.self) { t in
                                    Text("\(t)°C").tag(t)
                                }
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
                                ForEach(Array(stride(from: 15, through: 240, by: 15)), id: \.self) { m in
                                    Text("\(m) min").tag(m)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        formRow("Waves caught") {
                            Picker("", selection: $wavesCaught) {
                                ForEach(0...100, id: \.self) { c in
                                    Text("\(c)").tag(c)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        Picker("Quality", selection: $quality) {
                            ForEach(WaveQuality.allCases, id: \.self) { q in
                                Text(q.description).tag(q)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                        Picker("Crowd", selection: $crowdLevel) {
                            Text("—").tag(nil as Int?)
                            ForEach(1...5, id: \.self) { l in
                                Text("\(l)/5").tag(l as Int?)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                    }

                    formSection("Time (optional)") {
                        Toggle("Set start time", isOn: $useStartTime)
                            .tint(.waveAccent)
                        if useStartTime {
                            DatePicker("Start", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                                .tint(.waveAccent)
                        }
                        Picker("Moon phase", selection: $moonPhase) {
                            Text("—").tag(nil as MoonPhase?)
                            ForEach(MoonPhase.allCases, id: \.self) { p in
                                Text(p.rawValue).tag(p as MoonPhase?)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.waveAccent)
                    }

                    formSection("Equipment") {
                        if !viewModel.boards.isEmpty {
                            Picker("Board", selection: $selectedBoardId) {
                                Text("—").tag(nil as UUID?)
                                ForEach(viewModel.boards) { b in
                                    Text("\(b.name) (\(b.length))").tag(b.id as UUID?)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.waveAccent)
                        }
                        TextField("Board (manual)", text: $board)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
                        TextField("Wetsuit", text: $wetsuit)
                            .foregroundColor(.white)
                            .accentColor(.waveAccent)
                        Text("Tip: \(WetsuitTip.recommendation(for: waterTemp))")
                            .foregroundColor(.waveGray)
                            .font(.caption)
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
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.waveBackground, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSession()
                        dismiss()
                    }
                    .foregroundColor(.waveAccent)
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                selectedSpotId = viewModel.spots.first?.id
            }
            .sheet(isPresented: $showNewSpotSheet) {
                AddSpotView(viewModel: viewModel) { spot in
                    selectedSpotId = spot.id
                }
            }
        }
    }

    private func formSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .foregroundColor(.waveAccent)
                .font(.headline)
            VStack(spacing: 12) {
                content()
            }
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

    private func saveSession() {
        guard let spotId = selectedSpotId ?? viewModel.spots.first?.id,
              let spot = viewModel.spot(for: spotId) else { return }

        let boardName = selectedBoardId.flatMap { viewModel.board(for: $0)?.name } ?? (board.isEmpty ? nil : board)

        let session = SurfSession(
            id: UUID(),
            date: Date(),
            spotId: spotId,
            spotName: spot.name,
            waveHeight: waveHeight,
            wavePeriod: wavePeriod,
            swellDirection: swellDirection,
            windDirection: windDirection,
            windSpeed: windSpeed,
            waterTemperature: waterTemp,
            airTemperature: airTemp,
            tide: tide,
            quality: quality,
            crowdLevel: crowdLevel,
            sessionDuration: duration,
            wavesCaught: wavesCaught,
            bestWaveDescription: bestWave.isEmpty ? nil : bestWave,
            notes: notes.isEmpty ? nil : notes,
            boardUsed: boardName,
            wetsuitThickness: wetsuit.isEmpty ? nil : wetsuit,
            boardId: selectedBoardId,
            startTime: useStartTime ? startTime : nil,
            endTime: nil,
            moonPhase: moonPhase,
            photoNames: [],
            creationDate: Date()
        )
        viewModel.addSession(session)
    }
}
