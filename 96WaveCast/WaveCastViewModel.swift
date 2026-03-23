//
//  WaveCastViewModel.swift
//  96WaveCast
//
//  Created by Klara Mu on 26.02.2026.
//

import Foundation
import Combine

class WaveCastViewModel: ObservableObject {
    // MARK: - Published
    @Published var sessions: [SurfSession] = []
    @Published var spots: [SurfSpot] = []
    @Published var plans: [SurfPlan] = []
    @Published var boards: [Board] = []
    @Published var desiredConditions: DesiredConditions
    @Published var selectedSpotFilterId: UUID?
    @Published var selectedQualityFilter: WaveQuality?
    @Published var selectedWindFilter: WindDirection?

    init() {
        desiredConditions = DesiredConditions(
            minWaveHeight: 1.0,
            maxWaveHeight: 3.0,
            preferredWindDirections: [.offshore],
            minWaterTemp: 18,
            maxWaterTemp: 26,
            preferredSpots: [],
            notificationsEnabled: false
        )
    }

    // MARK: - Computed
    var lastSession: SurfSession? {
        sessions.max(by: { $0.date < $1.date })
    }

    var filteredSessions: [SurfSession] {
        var result = sessions

        if let spotId = selectedSpotFilterId {
            result = result.filter { $0.spotId == spotId }
        }
        if let quality = selectedQualityFilter {
            result = result.filter { $0.quality == quality }
        }
        if let wind = selectedWindFilter {
            result = result.filter { $0.windDirection == wind }
        }

        return result.sorted { $0.date > $1.date }
    }

    var totalSessions: Int { sessions.count }
    var totalWaves: Int { sessions.reduce(0) { $0 + $1.wavesCaught } }

    var averageWaveHeight: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0.0) { $0 + $1.waveHeight } / Double(sessions.count)
    }

    var bestSession: SurfSession? {
        sessions.max(by: { $0.wavesCaught < $1.wavesCaught })
    }

    var favoriteSpot: String? {
        let counts = Dictionary(grouping: sessions, by: { $0.spotId }).mapValues { $0.count }
        guard let topId = counts.max(by: { $0.value < $1.value })?.key,
              let top = spots.first(where: { $0.id == topId }) else { return nil }
        return top.name
    }

    var sessionsByMonth: [(month: Date, count: Int)] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: sessions) { s -> Date in
            let comps = cal.dateComponents([.year, .month], from: s.date)
            return cal.date(from: comps) ?? Date()
        }
        return grouped.map { (month: $0.key, count: $0.value.count) }
            .sorted { $0.month < $1.month }
    }

    var sessionsByQuality: [WaveQuality: Int] {
        Dictionary(grouping: sessions, by: { $0.quality }).mapValues { $0.count }
    }

    var topSpots: [TopSpotResult] {
        let counts = Dictionary(grouping: sessions, by: { $0.spotId }).mapValues { $0.count }
        return counts.compactMap { id, count -> TopSpotResult? in
            guard let s = spots.first(where: { $0.id == id }) else { return nil }
            return TopSpotResult(id: id, name: s.name, sessionCount: count)
        }
        .sorted { $0.sessionCount > $1.sessionCount }
    }

    // MARK: - Streaks
    var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var d = cal.startOfDay(for: Date())
        while sessions.contains(where: { cal.isDate($0.date, inSameDayAs: d) }) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: d) else { break }
            d = prev
        }
        return streak
    }

    var longestStreak: Int {
        let cal = Calendar.current
        let sortedDates = Set(sessions.map { cal.startOfDay(for: $0.date) }).sorted()
        guard !sortedDates.isEmpty else { return 0 }
        var maxStreak = 1
        var current = 1
        for i in 1..<sortedDates.count {
            let diff = cal.dateComponents([.day], from: sortedDates[i - 1], to: sortedDates[i]).day ?? 0
            if diff == 1 {
                current += 1
            } else {
                maxStreak = max(maxStreak, current)
                current = 1
            }
        }
        return max(maxStreak, current)
    }

    // MARK: - Plans
    var todayPlans: [SurfPlan] {
        plans.filter { Calendar.current.isDateInToday($0.date) }
    }

    var upcomingPlans: [SurfPlan] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return plans.filter { cal.startOfDay(for: $0.date) >= today }.sorted { $0.date < $1.date }
    }

    // MARK: - Analytics
    var sessionsByHour: [(hour: Int, count: Int)] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: sessions) { cal.component(.hour, from: $0.date) }
        return (0..<24).map { hour in
            (hour: hour, count: grouped[hour]?.count ?? 0)
        }
    }

    var sessionsByWeekday: [(weekday: Int, count: Int)] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: sessions) { cal.component(.weekday, from: $0.date) }
        return (1...7).map { day in
            (weekday: day, count: grouped[day]?.count ?? 0)
        }
    }

    var sessionsBySeason: [(season: String, count: Int)] {
        let cal = Calendar.current
        let groups = Dictionary(grouping: sessions) { session -> String in
            let month = cal.component(.month, from: session.date)
            switch month {
            case 12, 1, 2: return "Winter"
            case 3...5: return "Spring"
            case 6...8: return "Summer"
            default: return "Fall"
            }
        }
        return ["Winter", "Spring", "Summer", "Fall"].map { (season: $0, count: groups[$0]?.count ?? 0) }
    }

    var bestTimeOfDay: String {
        let best = sessionsByHour.max(by: { $0.count < $1.count })
        guard let h = best?.hour, best?.count ?? 0 > 0 else { return "—" }
        if h < 12 { return "Morning" }
        if h < 17 { return "Afternoon" }
        return "Evening"
    }

    var bestWeekday: String {
        let names = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        let best = sessionsByWeekday.max(by: { $0.count < $1.count })
        guard let d = best?.weekday, best?.count ?? 0 > 0 else { return "—" }
        return names[d]
    }

    // MARK: - Desired Conditions Match
    func sessionMatchesDesiredConditions(_ session: SurfSession) -> Bool {
        guard desiredConditions.minWaveHeight > 0 else { return false }
        let waveOk = session.waveHeight >= desiredConditions.minWaveHeight &&
            session.waveHeight <= desiredConditions.maxWaveHeight
        let windOk = desiredConditions.preferredWindDirections.isEmpty ||
            desiredConditions.preferredWindDirections.contains(session.windDirection)
        let tempOk = session.waterTemperature >= desiredConditions.minWaterTemp &&
            session.waterTemperature <= desiredConditions.maxWaterTemp
        let spotOk = desiredConditions.preferredSpots.isEmpty ||
            desiredConditions.preferredSpots.contains(session.spotId)
        return waveOk && windOk && tempOk && spotOk
    }

    var lastSessionMatchesDesiredConditions: Bool {
        guard let last = lastSession else { return false }
        return sessionMatchesDesiredConditions(last)
    }

    // MARK: - Achievements
    var allAchievements: [Achievement] {
        let firstSession = sessions.min(by: { $0.date < $1.date })
        let epicSession = sessions.first { $0.quality == .epic }
        let spotCount = Set(sessions.map { $0.spotId }).count
        let waves100Session = sessions.first { $0.wavesCaught >= 100 }

        return [
            Achievement(id: "first_session", title: "First Wave", description: "Log your first session",
                       icon: "figure.surfing", unlockedAt: firstSession?.date, progress: firstSession != nil ? 1 : 0, target: 1),
            Achievement(id: "10_sessions", title: "Getting Started", description: "10 sessions logged",
                       icon: "10.circle", unlockedAt: totalSessions >= 10 ? sessions.sorted(by: { $0.date < $1.date }).dropFirst(9).first?.date : nil,
                       progress: min(totalSessions, 10), target: 10),
            Achievement(id: "epic_session", title: "Epic!", description: "Log an epic session",
                       icon: "star.fill", unlockedAt: epicSession?.date, progress: epicSession != nil ? 1 : 0, target: 1),
            Achievement(id: "5_spots", title: "Explorer", description: "Surf at 5 different spots",
                       icon: "mappin.circle", unlockedAt: spotCount >= 5 ? sessions.first?.date : nil,
                       progress: min(spotCount, 5), target: 5),
            Achievement(id: "100_waves", title: "Wave Machine", description: "Catch 100 waves in one session",
                       icon: "water.waves", unlockedAt: waves100Session?.date, progress: waves100Session != nil ? 1 : 0, target: 1),
            Achievement(id: "1000_waves", title: "Ocean Rider", description: "1000 total waves",
                       icon: "trophy.fill", unlockedAt: totalWaves >= 1000 ? sessions.first?.date : nil,
                       progress: min(totalWaves, 1000), target: 1000),
            Achievement(id: "week_streak", title: "Week Warrior", description: "7 day streak",
                       icon: "flame.fill", unlockedAt: longestStreak >= 7 ? sessions.first?.date : nil,
                       progress: min(longestStreak, 7), target: 7),
        ]
    }

    // MARK: - Persistence
    private let sessionsKey = "wavecast_sessions"
    private let spotsKey = "wavecast_spots"
    private let plansKey = "wavecast_plans"
    private let boardsKey = "wavecast_boards"
    private let desiredKey = "wavecast_desired"
    func saveToUserDefaults() {
        if let data = try? JSONEncoder().encode(sessions) { UserDefaults.standard.set(data, forKey: sessionsKey) }
        if let data = try? JSONEncoder().encode(spots) { UserDefaults.standard.set(data, forKey: spotsKey) }
        if let data = try? JSONEncoder().encode(plans) { UserDefaults.standard.set(data, forKey: plansKey) }
        if let data = try? JSONEncoder().encode(boards) { UserDefaults.standard.set(data, forKey: boardsKey) }
        if let data = try? JSONEncoder().encode(desiredConditions) { UserDefaults.standard.set(data, forKey: desiredKey) }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([SurfSession].self, from: data) { sessions = decoded }
        if let data = UserDefaults.standard.data(forKey: spotsKey),
           let decoded = try? JSONDecoder().decode([SurfSpot].self, from: data) { spots = decoded }
        if let data = UserDefaults.standard.data(forKey: plansKey),
           let decoded = try? JSONDecoder().decode([SurfPlan].self, from: data) { plans = decoded }
        if let data = UserDefaults.standard.data(forKey: boardsKey),
           let decoded = try? JSONDecoder().decode([Board].self, from: data) { boards = decoded }
        if let data = UserDefaults.standard.data(forKey: desiredKey),
           let decoded = try? JSONDecoder().decode(DesiredConditions.self, from: data) { desiredConditions = decoded }
        if spots.isEmpty { loadDemoData() }
    }

    // MARK: - Spots
    @discardableResult
    func addSpot(name: String, location: String, notes: String?) -> SurfSpot {
        let spot = SurfSpot(
            id: UUID(),
            name: name,
            location: location,
            favoriteSpots: nil,
            notes: notes,
            isFavorite: false
        )
        spots.append(spot)
        saveToUserDefaults()
        return spot
    }

    func updateSpot(_ spot: SurfSpot) {
        if let i = spots.firstIndex(where: { $0.id == spot.id }) {
            spots[i] = spot
            saveToUserDefaults()
        }
    }

    func deleteSpot(_ spot: SurfSpot) {
        let hasSessions = sessions.contains { $0.spotId == spot.id }
        if !hasSessions {
            spots.removeAll { $0.id == spot.id }
            saveToUserDefaults()
        }
    }

    func toggleFavoriteSpot(_ spot: SurfSpot) {
        if let i = spots.firstIndex(where: { $0.id == spot.id }) {
            spots[i].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func canDeleteSpot(_ spot: SurfSpot) -> Bool {
        !sessions.contains { $0.spotId == spot.id }
    }

    // MARK: - Sessions
    func addSession(_ session: SurfSession) {
        sessions.append(session)
        saveToUserDefaults()
    }

    func updateSession(_ session: SurfSession) {
        if let i = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[i] = session
            saveToUserDefaults()
        }
    }

    func deleteSession(_ session: SurfSession) {
        sessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    func quickAddSession(waveHeight: Double, windDirection: WindDirection, quality: WaveQuality) {
        guard let spot = spots.first else { return }
        let session = SurfSession(
            id: UUID(),
            date: Date(),
            spotId: spot.id,
            spotName: spot.name,
            waveHeight: waveHeight,
            wavePeriod: nil,
            swellDirection: .west,
            windDirection: windDirection,
            windSpeed: nil,
            waterTemperature: 20,
            airTemperature: 22,
            tide: nil,
            quality: quality,
            crowdLevel: nil,
            sessionDuration: 60,
            wavesCaught: 10,
            bestWaveDescription: nil,
            notes: nil,
            boardUsed: nil,
            wetsuitThickness: nil,
            boardId: nil,
            startTime: nil,
            endTime: nil,
            moonPhase: nil,
            photoNames: [],
            creationDate: Date()
        )
        sessions.append(session)
        saveToUserDefaults()
    }

    // MARK: - Helpers
    func getSpotStats(_ spotId: UUID) -> (sessions: Int, avgWaveHeight: Double) {
        let list = sessions.filter { $0.spotId == spotId }
        let count = list.count
        let avg = count > 0 ? list.reduce(0.0) { $0 + $1.waveHeight } / Double(count) : 0
        return (count, avg)
    }

    func spot(for id: UUID) -> SurfSpot? {
        spots.first { $0.id == id }
    }

    func board(for id: UUID) -> Board? {
        boards.first { $0.id == id }
    }

    // MARK: - Plans
    func addPlan(spotId: UUID, spotName: String, date: Date, plannedTime: String?, notes: String?) {
        let plan = SurfPlan(
            id: UUID(),
            date: date,
            spotId: spotId,
            spotName: spotName,
            plannedTime: plannedTime,
            notes: notes,
            creationDate: Date()
        )
        plans.append(plan)
        saveToUserDefaults()
    }

    func deletePlan(_ plan: SurfPlan) {
        plans.removeAll { $0.id == plan.id }
        saveToUserDefaults()
    }

    func updatePlan(_ plan: SurfPlan) {
        if let i = plans.firstIndex(where: { $0.id == plan.id }) {
            plans[i] = plan
            saveToUserDefaults()
        }
    }

    // MARK: - Boards
    @discardableResult
    func addBoard(name: String, length: String, type: BoardType) -> Board {
        let board = Board(id: UUID(), name: name, length: length, type: type)
        boards.append(board)
        saveToUserDefaults()
        return board
    }

    func deleteBoard(_ board: Board) {
        boards.removeAll { $0.id == board.id }
        saveToUserDefaults()
    }

    func updateBoard(_ board: Board) {
        if let i = boards.firstIndex(where: { $0.id == board.id }) {
            boards[i] = board
            saveToUserDefaults()
        }
    }

    func updateDesiredConditions(_ conditions: DesiredConditions) {
        desiredConditions = conditions
        saveToUserDefaults()
    }

    // MARK: - Demo
    private func loadDemoData() {
        let s1 = SurfSpot(id: UUID(), name: "Pipeline", location: "Bali, Indonesia", favoriteSpots: nil, notes: "Best left reef", isFavorite: true)
        let s2 = SurfSpot(id: UUID(), name: "Superbank", location: "Portugal", favoriteSpots: nil, notes: "Powerful tubes", isFavorite: false)
        let s3 = SurfSpot(id: UUID(), name: "Jeffreys Bay", location: "Australia", favoriteSpots: nil, notes: "Long rights", isFavorite: false)
        spots = [s1, s2, s3]

        let sess1 = SurfSession(
            id: UUID(),
            date: Date().addingTimeInterval(-86400 * 2),
            spotId: s1.id,
            spotName: s1.name,
            waveHeight: 2.5,
            wavePeriod: 14,
            swellDirection: .west,
            windDirection: .offshore,
            windSpeed: 5,
            waterTemperature: 27,
            airTemperature: 30,
            tide: "High",
            quality: .epic,
            crowdLevel: 3,
            sessionDuration: 120,
            wavesCaught: 25,
            bestWaveDescription: "50m tube",
            notes: "Perfect conditions",
            boardUsed: "5'8 Fish",
            wetsuitThickness: "Rashguard",
            boardId: nil,
            startTime: nil,
            endTime: nil,
            moonPhase: nil,
            photoNames: [],
            creationDate: Date()
        )
        let sess2 = SurfSession(
            id: UUID(),
            date: Date().addingTimeInterval(-86400 * 7),
            spotId: s2.id,
            spotName: s2.name,
            waveHeight: 3.0,
            wavePeriod: 12,
            swellDirection: .northwest,
            windDirection: .crossshore,
            windSpeed: 10,
            waterTemperature: 18,
            airTemperature: 20,
            tide: "Low",
            quality: .good,
            crowdLevel: 4,
            sessionDuration: 90,
            wavesCaught: 15,
            bestWaveDescription: nil,
            notes: "Crowded",
            boardUsed: "6'0 Shortboard",
            wetsuitThickness: "3/2",
            boardId: nil,
            startTime: nil,
            endTime: nil,
            moonPhase: nil,
            photoNames: [],
            creationDate: Date()
        )
        sessions = [sess1, sess2]
        saveToUserDefaults()
    }
}
