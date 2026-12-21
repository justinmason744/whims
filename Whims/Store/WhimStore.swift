import SwiftUI

@Observable
class WhimStore {
    var completedWhims: [CompletedWhim] = []

    // MARK: - Derived Stats

    var currentStreak: Int {
        var streak = 0
        let calendar = Calendar.current
        var checkDate = Date.now
        while completedWhims.contains(where: { calendar.isDate($0.date, inSameDayAs: checkDate) }) {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = previous
        }
        return streak
    }

    var totalCompleted: Int { completedWhims.count }

    var favoriteFeeling: Feeling? {
        let feelings = completedWhims.compactMap { $0.feeling }
        guard !feelings.isEmpty else { return nil }
        let counts = Dictionary(grouping: feelings, by: { $0 }).mapValues { $0.count }
        return counts.max(by: { $0.value < $1.value })?.key
    }

    var favoriteFeelingEmoji: String? {
        favoriteFeeling?.emoji
    }

    // MARK: - Persistence

    private var fileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("completed_whims.json")
    }

    init() {
        load()
    }

    func save(_ whim: CompletedWhim) {
        completedWhims.append(whim)
        writeToDisk()
    }

    @discardableResult
    func updateLatest(feeling: Feeling?, reactionEmoji: String?, note: String?, media: WhimMedia?) -> CompletedWhim? {
        guard !completedWhims.isEmpty else { return nil }
        completedWhims[completedWhims.count - 1].feeling = feeling
        completedWhims[completedWhims.count - 1].reactionEmoji = reactionEmoji
        completedWhims[completedWhims.count - 1].note = note
        completedWhims[completedWhims.count - 1].media = media
        writeToDisk()
        return completedWhims[completedWhims.count - 1]
    }

    @discardableResult
    func saveOrUpdateToday(
        whimId: String,
        feeling: Feeling?,
        reactionEmoji: String?,
        note: String?,
        media: WhimMedia?
    ) -> CompletedWhim {
        let calendar = Calendar.current

        if let idx = completedWhims.indices.last(where: { calendar.isDateInToday(completedWhims[$0].date) }) {
            completedWhims[idx].feeling = feeling
            completedWhims[idx].reactionEmoji = reactionEmoji
            completedWhims[idx].note = note
            completedWhims[idx].media = media
            writeToDisk()
            return completedWhims[idx]
        }

        let created = CompletedWhim(
            id: UUID(),
            whimId: whimId,
            date: Date.now,
            feeling: feeling,
            reactionEmoji: reactionEmoji,
            note: note,
            media: media
        )
        completedWhims.append(created)
        writeToDisk()
        return created
    }

    func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([CompletedWhim].self, from: data) else { return }
        completedWhims = decoded
    }

    func delete(_ whim: CompletedWhim) {
        completedWhims.removeAll { $0.id == whim.id }
        writeToDisk()
    }

    @discardableResult
    func toggleFavorite(for id: UUID) -> CompletedWhim? {
        guard let index = completedWhims.firstIndex(where: { $0.id == id }) else { return nil }
        completedWhims[index].isFavorite.toggle()
        writeToDisk()
        return completedWhims[index]
    }

    func deleteAll() {
        completedWhims = []
        try? FileManager.default.removeItem(at: fileURL)
    }

    // MARK: - Milestones

    func milestoneToShow() -> Int? {
        let milestones = [100, 30, 7]
        for m in milestones where currentStreak == m {
            return m
        }
        return nil
    }

    // MARK: - Queries

    func hasCompletedToday() -> Bool {
        let calendar = Calendar.current
        return completedWhims.contains { calendar.isDateInToday($0.date) }
    }

    func hasJoinedToday() -> Bool {
        hasCompletedToday()
    }

    // MARK: - Disk Writing

    func writeToDisk() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(completedWhims) else { return }
        try? data.write(to: fileURL)
    }
}
