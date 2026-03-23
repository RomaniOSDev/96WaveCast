//
//  Models.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import SwiftUI

enum WindDirection: String, CaseIterable, Codable {
    case offshore = "Offshore"
    case onshore = "Onshore"
    case crossshore = "Cross-shore"
    case variable = "Variable"
    
    var icon: String {
        switch self {
        case .offshore: return "arrow.up.circle"
        case .onshore: return "arrow.down.circle"
        case .crossshore: return "arrow.left.and.right.circle"
        case .variable: return "questionmark.circle"
        }
    }
    
    var shortLabel: String {
        switch self {
        case .offshore: return "Off"
        case .onshore: return "On"
        case .crossshore: return "Cross"
        case .variable: return "Var"
        }
    }
}

enum SwellDirection: String, CaseIterable, Codable {
    case north = "North"
    case northeast = "NE"
    case east = "East"
    case southeast = "SE"
    case south = "South"
    case southwest = "SW"
    case west = "West"
    case northwest = "NW"
    
    var icon: String {
        "arrow.up.circle"
    }
}

enum WaveQuality: Int, CaseIterable, Codable {
    case terrible = 1
    case poor = 2
    case fair = 3
    case good = 4
    case epic = 5
    
    var description: String {
        switch self {
        case .terrible: return "Terrible"
        case .poor: return "Poor"
        case .fair: return "Fair"
        case .good: return "Good"
        case .epic: return "Epic!"
        }
    }
    
    var color: Color {
        switch self {
        case .terrible, .poor: return .waveAccent.opacity(0.5)
        case .fair: return .waveAccent
        case .good, .epic: return .waveAccent
        }
    }
}

struct SurfSpot: Identifiable, Codable {
    let id: UUID
    var name: String
    var location: String
    var favoriteSpots: [String]?
    var notes: String?
    var isFavorite: Bool
}

struct SurfSession: Identifiable, Codable {
    let id: UUID
    let date: Date
    var spotId: UUID
    var spotName: String
    
    var waveHeight: Double
    var wavePeriod: Int?
    var swellDirection: SwellDirection
    var windDirection: WindDirection
    var windSpeed: Int?
    var waterTemperature: Int
    var airTemperature: Int
    var tide: String?
    
    var quality: WaveQuality
    var crowdLevel: Int?
    
    var sessionDuration: Int
    var wavesCaught: Int
    var bestWaveDescription: String?
    var notes: String?
    
    var boardUsed: String?
    var wetsuitThickness: String?
    var boardId: UUID?
    var startTime: Date?
    var endTime: Date?
    var moonPhase: MoonPhase?

    var photoNames: [String] = []

    let creationDate: Date
}

struct SurfStats {
    var totalSessions: Int
    var totalWaves: Int
    var averageWaveHeight: Double
    var bestSession: SurfSession?
    var favoriteSpot: String?
    var bestMonth: String?
}

struct TopSpotResult: Identifiable {
    let id: UUID
    let name: String
    let sessionCount: Int
}

// MARK: - Moon Phase
enum MoonPhase: String, CaseIterable, Codable {
    case newMoon = "New Moon"
    case waxingCrescent = "Waxing Crescent"
    case firstQuarter = "First Quarter"
    case waxingGibbous = "Waxing Gibbous"
    case fullMoon = "Full Moon"
    case waningGibbous = "Waning Gibbous"
    case lastQuarter = "Last Quarter"
    case waningCrescent = "Waning Crescent"

    var icon: String {
        switch self {
        case .newMoon: return "moon"
        case .waxingCrescent: return "moon"
        case .firstQuarter: return "moon"
        case .waxingGibbous: return "moon.fill"
        case .fullMoon: return "moon.fill"
        case .waningGibbous: return "moon.fill"
        case .lastQuarter: return "moon"
        case .waningCrescent: return "moon"
        }
    }
}

// MARK: - Surf Plan
struct SurfPlan: Identifiable, Codable {
    let id: UUID
    var date: Date
    var spotId: UUID
    var spotName: String
    var plannedTime: String?  // e.g. "06:00" or "Dawn"
    var notes: String?
    let creationDate: Date
}

// MARK: - Desired Conditions (for future API notifications)
struct DesiredConditions: Codable {
    var minWaveHeight: Double
    var maxWaveHeight: Double
    var preferredWindDirections: [WindDirection]
    var minWaterTemp: Int
    var maxWaterTemp: Int
    var preferredSpots: [UUID]
    var notificationsEnabled: Bool
}

// MARK: - Board
struct Board: Identifiable, Codable {
    let id: UUID
    var name: String
    var length: String  // e.g. "6'0"
    var type: BoardType
}

enum BoardType: String, CaseIterable, Codable {
    case shortboard = "Shortboard"
    case longboard = "Longboard"
    case fish = "Fish"
    case hybrid = "Hybrid"
    case gun = "Gun"
    case funboard = "Funboard"
    case other = "Other"
}

// MARK: - Achievement
struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var unlockedAt: Date?
    var progress: Int
    var target: Int

    var isUnlocked: Bool { unlockedAt != nil }
}
