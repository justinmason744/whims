import Foundation

#if DEBUG
extension WhimStore {
    /// Seeds 14 days of fixture data for dev. Each whim appears twice —
    /// once with a photo, once without. Alternates through the full catalog
    /// so the History carousel shows both states interleaved.
    ///
    /// No-ops if the store already has data, so this won't clobber real
    /// user photos or a previous seed run. Call `deleteAll()` first if
    /// you want to re-seed from scratch.
    func seedIfEmpty() {
        guard completedWhims.isEmpty else { return }

        let calendar = Calendar.current
        let today = Date()

        // Oldest → newest. (whimId, feeling, note, photoAsset — nil = no photo)
        let fixtures: [(whimId: String, feeling: Feeling, note: String, photo: String?)] = [
            // Cycle 1
            ("1", .grateful, "Dropped off a bouquet at Maya's door with a note. Felt nice to do something small.",    "seed_flowers"),
            ("2", .calm,     "Took the long route through Burns Park. Never realized how nice it was.",               nil),
            ("3", .grateful, "Hit up my boy Tyson and we got chai. Def gonna try and stay in touch.",                 "seed_chai"),
            ("4", .hopeful,  "Made miso pasta for the first time. Used way too much butter, no regrets.",             nil),
            ("5", .hopeful,  "Told my sister I admire how she handles our parents' stuff. She needed to hear it.",    "seed_admiration"),
            ("6", .good,     "Told the barista her earrings were unreal. She gave me a free pastry.",                 nil),
            ("8", .hopeful,  "Listed three things I learned about myself this semester. Wild to see in writing.",     "seed_journal"),
            // Cycle 2 — photo/no-photo flipped per whim
            ("1", .good,     "Grabbed peonies for mom on the way home. She FaceTimed me crying.",                     nil),
            ("2", .hype,     "Walked through the arb at sunset. Didn't check my phone once.",                         "seed_walk"),
            ("3", .grateful, "Texted Sam after almost a year. We're getting dinner next week.",                       nil),
            ("4", .great,    "Tried that spicy tuna rice bowl I kept seeing. 9/10, making it again.",                 "seed_cooking"),
            ("5", .hopeful,  "Told my roommate he's the most consistent person I know. Weird silence but worth it.",  nil),
            ("6", .good,     "Complimented a stranger's dog on Main. Best interaction of the week.",                  "seed_compliment"),
            ("8", .calm,     "Wrote down what I actually retained from my ML class. Felt good to do the exercise.",   nil),
        ]

        for (i, f) in fixtures.enumerated() {
            let daysAgo = fixtures.count - i   // oldest = 14 days ago, newest = 1 day ago
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: today) else { continue }

            let entry = CompletedWhim(
                id: UUID(),
                whimId: f.whimId,
                date: date,
                feeling: f.feeling,
                note: f.note,
                media: f.photo.map { .photo(filename: "\($0).jpg") }
            )
            completedWhims.append(entry)
        }
        writeToDisk()
    }
}
#endif
