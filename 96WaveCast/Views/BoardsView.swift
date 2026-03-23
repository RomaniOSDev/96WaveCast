//
//  BoardsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct BoardsView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @State private var showAddBoard = false

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.boards) { board in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(board.name)
                                .foregroundColor(.white)
                                .font(.headline)
                            Text("\(board.length) · \(board.type.rawValue)")
                                .foregroundColor(.waveGray)
                                .font(.caption)
                        }
                        Spacer()
                        Button(role: .destructive) {
                            viewModel.deleteBoard(board)
                        } label: {
                            Image(systemName: "trash")
                        }
                    }
                    .waveCardCompact(cornerRadius: 14, padding: 16)
                }
                if viewModel.boards.isEmpty {
                    Text("No boards yet. Add your first board.")
                        .foregroundColor(.waveGray)
                        .padding()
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
        .navigationTitle("Boards")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddBoard = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.waveAccent)
                }
            }
        }
        .sheet(isPresented: $showAddBoard) {
            AddBoardView(viewModel: viewModel)
        }
    }
}

struct AddBoardView: View {
    @ObservedObject var viewModel: WaveCastViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var length = "6'0"
    @State private var type: BoardType = .shortboard

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                    TextField("Length (e.g. 6'0)", text: $length)
                        .foregroundColor(.white)
                        .accentColor(.waveAccent)
                    Picker("Type", selection: $type) {
                        ForEach(BoardType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .tint(.waveAccent)
                } header: {
                    Text("Board").foregroundColor(.waveAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .background(
                ZStack {
                    LinearGradient.waveBackground
                    RadialGradient.waveGlow
                }
            )
            .navigationTitle("Add Board")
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
                        viewModel.addBoard(name: name.trimmingCharacters(in: .whitespaces), length: length, type: type)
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
