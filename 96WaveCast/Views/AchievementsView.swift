//
//  AchievementsView.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

struct AchievementsView: View {
    @ObservedObject var viewModel: WaveCastViewModel

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                HStack(spacing: 16) {
                    streakCard("Current", viewModel.currentStreak)
                    streakCard("Longest", viewModel.longestStreak)
                }
                .padding(.horizontal)

                Text("Achievements")
                    .foregroundColor(.waveAccent)
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                ForEach(viewModel.allAchievements, id: \.id) { a in
                    AchievementCard(achievement: a)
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
        .navigationTitle("Achievements")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color.waveBackground, for: .navigationBar)
    }

    private func streakCard(_ title: String, _ value: Int) -> some View {
        VStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .foregroundColor(.waveAccent)
                .font(.title)
            Text("\(value)")
                .foregroundColor(.white)
                .font(.title2)
                .bold()
            Text(title)
                .foregroundColor(.waveGray)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient.waveCardGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.waveCardHighlight, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 3)
    }
}

struct AchievementCard: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(achievement.isUnlocked ? .waveAccent : .waveGray.opacity(0.5))
                .frame(width: 40, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(achievement.title)
                    .foregroundColor(achievement.isUnlocked ? .white : .waveGray)
                    .font(.headline)
                Text(achievement.description)
                    .foregroundColor(.waveGray)
                    .font(.caption)
                if achievement.target > 1 {
                    ProgressView(value: Double(achievement.progress), total: Double(achievement.target))
                        .tint(.waveAccent)
                }
            }

            Spacer()

            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.waveAccent)
            }
        }
        .waveCardCompact(cornerRadius: 14, padding: 16)
    }
}
