import Foundation

struct WhimProvider {
    static let allWhims: [Whim] = [
        Whim(
            id: "1",
            text: "Bring flowers to a friend.",
            type: .outward,
            illustration: "flower",
            activeText: "You and {count} others are giving a friend flowers today.",
            notePlaceholder: "Who did you give flowers to? How did they react?"
        ),
        Whim(
            id: "2",
            text: "Walk through a new neighborhood.",
            type: .inward,
            illustration: "walk",
            activeText: "You and {count} others are walking a new area today.",
            notePlaceholder: "Where did you go? What did you discover?"
        ),
        Whim(
            id: "3",
            text: "Text someone you miss.",
            type: .outward,
            illustration: "phone",
            activeText: "You and {count} others are texting someone they miss today.",
            notePlaceholder: "Who did you reach out to? What did you talk about?"
        ),
        Whim(
            id: "4",
            text: "Cook something you've never made before.",
            type: .inward,
            illustration: "cook",
            activeText: "You and {count} others are cooking something new today.",
            notePlaceholder: "What did you make? Did it work out? How did it taste?"
        ),
        Whim(
            id: "5",
            text: "Tell a friend one specific thing you admire about them.",
            type: .outward,
            illustration: "wave",
            activeText: "You and {count} others are sharing an admiration today.",
            notePlaceholder: "Who did you tell? What do you admire about them?"
        ),
        Whim(
            id: "6",
            text: "Compliment a random person.",
            type: .outward,
            illustration: "wave",
            activeText: "You and {count} others are complimenting someone today.",
            notePlaceholder: "Who did you compliment? What did you say?"
        ),
        Whim(
            id: "8",
            text: "List what you learned today.",
            type: .inward,
            illustration: "writing",
            activeText: "You and {count} others are listing what they learned today.",
            notePlaceholder: "What did you learn today? What surprised you?"
        )
    ]

    static func whimForDate(_ date: Date = .now) -> Whim {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let index = (dayOfYear - 1) % allWhims.count
        return allWhims[index]
    }

    /// Returns the default whim and up to 3 deterministic alternatives for a given date.
    static func whimsForDate(_ date: Date = .now) -> (default: Whim, alternatives: [Whim]) {
        let primary = whimForDate(date)
        let alts = alternativesForDate(date)
        return (default: primary, alternatives: alts)
    }

    /// Up to 3 deterministic alternatives distinct from the default and from each other.
    static func alternativesForDate(_ date: Date = .now) -> [Whim] {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let primaryIndex = (dayOfYear - 1) % allWhims.count
        let count = allWhims.count

        // Use distinct offsets seeded by the day to pick alternatives
        var indices: [Int] = []
        for offset in 1...count {
            let candidate = (primaryIndex + offset * 3) % count
            if candidate != primaryIndex && !indices.contains(candidate) {
                indices.append(candidate)
            }
            if indices.count == 3 { break }
        }
        return indices.map { allWhims[$0] }
    }
}
