import Foundation
import WhimsCore

/// An in-memory backend for previews, tests and the prototype build. Implements every repository,
/// so swapping in the live Supabase implementation later changes one line in the app.
///
/// Image refs it hands out are asset names (`p237`, `a_maya`) that the app's demo catalog provides.
public actor FakeBackend: DayRepository, FriendsRepository, AccountService {
    private var acct: Account
    private var mine: [WhimDay: DayRecord]
    private var friendList: [Person]
    private var friendDaysByDay: [WhimDay: [FriendDay]]
    private var pending: [FriendRequest]

    /// An empty backend: no friends, no days. The cold start.
    public init(me: Person = FakeBackend.justin) {
        acct = Account(me: me)
        mine = [:]
        friendList = []
        friendDaysByDay = [:]
        pending = []
    }

    /// A backend with three weeks of history, three friends and one request, relative to `today`.
    public static func seeded(today: WhimDay, now: Date = .now, schedule: Schedule = .bundled) -> FakeBackend {
        let backend = FakeBackend()
        let seed = Seed(today: today, now: now, schedule: schedule)
        Task { await backend.load(seed) }
        return backend
    }

    /// Same as `seeded`, but waits until the data is in place.
    public static func seededReady(today: WhimDay, now: Date = .now, schedule: Schedule = .bundled) async -> FakeBackend {
        let backend = FakeBackend()
        await backend.load(Seed(today: today, now: now, schedule: schedule))
        return backend
    }

    private func load(_ seed: Seed) {
        mine = Dictionary(uniqueKeysWithValues: seed.mine.map { ($0.day, $0) })
        friendList = seed.friends
        friendDaysByDay = Dictionary(grouping: seed.friendDays, by: \.day)
        pending = seed.requests
    }

    // MARK: DayRepository

    public func record(for day: WhimDay) -> DayRecord? { mine[day] }

    public func records(from start: WhimDay, through end: WhimDay) -> [DayRecord] {
        mine.values.filter { $0.day >= start && $0.day <= end }.sorted { $0.day > $1.day }
    }

    public func markDone(_ done: Done) {
        mine[done.day] = DayRecord(done: done, note: nil)
    }

    public func save(_ note: Note) throws {
        guard let record = mine[note.day] else { throw RepositoryError.notDone }
        var sent = note
        sent.delivery = .sent
        mine[note.day] = DayRecord(done: record.done, note: sent)
    }

    public func deleteNote(on day: WhimDay) throws {
        guard let record = mine[day] else { throw RepositoryError.notDone }
        mine[day] = DayRecord(done: record.done, note: nil)
    }

    public func undoDone(on day: WhimDay) {
        mine[day] = nil
    }

    // MARK: FriendsRepository

    public func friendDays(on day: WhimDay) -> [FriendDay] {
        let current = Set(friendList.map(\.id))
        return (friendDaysByDay[day] ?? [])
            .filter { current.contains($0.person.id) && !acct.muted.contains($0.person.id) }
            .sorted { $0.done.at > $1.done.at }
    }

    public func days(of person: Person.ID, from start: WhimDay, through end: WhimDay) -> [FriendDay] {
        friendDaysByDay.values.joined()
            .filter { $0.person.id == person && $0.day >= start && $0.day <= end }
            .sorted { $0.day > $1.day }
    }

    public func nice(_ id: FriendDay.ID, on: Bool) throws {
        for (day, list) in friendDaysByDay {
            if let index = list.firstIndex(where: { $0.id == id }) {
                friendDaysByDay[day]?[index].isNicedByMe = on
                return
            }
        }
        throw RepositoryError.notFound
    }

    public func friends() -> [Person] { friendList }

    public func requests() -> [FriendRequest] { pending }

    public func answer(_ id: FriendRequest.ID, accept: Bool) throws {
        guard let index = pending.firstIndex(where: { $0.id == id }) else { throw RepositoryError.notFound }
        let request = pending.remove(at: index)
        if accept { friendList.insert(request.from, at: 0) }
    }

    public func remove(_ id: Person.ID) {
        friendList.removeAll { $0.id == id }
    }

    // MARK: AccountService

    public func account() -> Account { acct }

    public func signIn(with _: SignInProvider) { acct.isSignedIn = true }

    public func setDefaultAudience(_ audience: Audience) { acct.defaultAudience = audience }

    public func setNotifications(_ settings: NotificationSettings) { acct.notifications = settings }

    public func setName(_ name: String) { acct.me.name = name }

    public func setAvatar(_ avatar: ImageRef) { acct.me.avatar = avatar }

    public func setMuted(_ id: Person.ID, muted: Bool) {
        if muted { acct.muted.insert(id) } else { acct.muted.remove(id) }
    }

    public func block(_ person: Person) {
        friendList.removeAll { $0.id == person.id }
        if !acct.blocked.contains(person) { acct.blocked.append(person) }
    }

    public func unblock(_ id: Person.ID) { acct.blocked.removeAll { $0.id == id } }

    public func inviteLink() -> URL { URL(string: "https://whims.app/i/\(acct.me.id.rawValue)")! }

    public func codeLink() -> URL { URL(string: "https://whims.app/c/\(acct.me.id.rawValue)")! }

    public func signOut() { acct.isSignedIn = false }

    public func deleteAccount() {
        let me = acct.me
        acct = Account(me: me)
        mine = [:]
        friendList = []
        friendDaysByDay = [:]
        pending = []
    }
}

public extension FakeBackend {
    /// You, in the prototype.
    static let justin = Person(id: .init("me"), name: "Justin", avatar: ImageRef("a_justin"))
    static let alex = Person(id: .init("alex"), name: "Alex", avatar: ImageRef("a_alex"))
    static let leo = Person(id: .init("leo"), name: "Leo", avatar: ImageRef("a_leo"))
    static let theo = Person(id: .init("theo"), name: "Theo", avatar: ImageRef("a_theo"))
    static let nina = Person(id: .init("nina"), name: "Nina", avatar: ImageRef("a_nina"))
    static let ana = Person(id: .init("ana"), name: "Ana", avatar: ImageRef("a_ana"))
    static let maya = Person(id: .init("maya"), name: "Maya", avatar: ImageRef("a_maya"))
    static let jordan = Person(id: .init("jordan"), name: "Jordan", avatar: ImageRef("a_jordan"))
    static let sam = Person(id: .init("sam"), name: "Sam", avatar: ImageRef("a_sam"))
    static let priya = Person(id: .init("priya"), name: "Priya", avatar: ImageRef("a_priya"))
}

/// Believable recent history, built relative to today so the prototype never looks stale.
/// Every note's line and photo fit the kind of whim scheduled for its day.
struct Seed {
    let mine: [DayRecord]
    let friends: [Person]
    let friendDays: [FriendDay]
    let requests: [FriendRequest]

    init(today: WhimDay, now: Date, schedule: Schedule) {
        let maker = Maker(today: today, now: now, schedule: schedule)
        mine = Self.myDays.map { entry in
            DayRecord(
                done: maker.done(entry.back, hour: 9 + entry.back % 9, minute: (entry.back * 7) % 60),
                note: maker.note(entry, variant: 2)
            )
        }
        friends = [
            FakeBackend.maya,
            FakeBackend.jordan,
            FakeBackend.sam,
            FakeBackend.alex,
            FakeBackend.leo,
            FakeBackend.theo,
            FakeBackend.nina,
            FakeBackend.ana
        ]
        // Within a day, every third friend did the other whim, and each friend gets a different line.
        var seenOnDay: [Int: Int] = [:]
        friendDays = Self.friendEntries.map { entry in
            let position = seenOnDay[entry.day.back, default: 0]
            seenOnDay[entry.day.back] = position + 1
            let other = position % 3 == 2
            return FriendDay(
                person: entry.person,
                done: maker.done(entry.day.back, hour: entry.hour, minute: entry.minute, other: other),
                note: maker.note(entry.day, variant: other ? position / 3 : position - position / 3, other: other, salt: position)
            )
        }
        requests = [FriendRequest(from: FakeBackend.priya, createdAt: now.addingTimeInterval(-3600 * 5))]
    }

    /// One seeded day: how many days back, and which parts the note has. No parts means done with no note.
    struct Day {
        let back: Int
        var photo = false
        var line = false
        var feeling: FeelingPreset?

        var hasNote: Bool { photo || line || feeling != nil }
    }

    struct FriendEntry {
        let person: Person
        let day: Day
        let hour: Int
        var minute = 0
    }

    private struct Maker {
        let today: WhimDay
        let now: Date
        let schedule: Schedule

        func whim(_ back: Int, other: Bool) -> Whim {
            let daily = schedule.dailyWhims(for: today.advanced(by: -back))
            // Today's other whim stays the main one, so today's feed matches what you see on Today.
            return other && back > 0 ? daily.other : daily.main
        }

        func done(_ back: Int, hour: Int, minute: Int = 0, other: Bool = false) -> Done {
            let day = today.advanced(by: -back)
            let offset = -back * 86400 + (hour - 12) * 3600 + minute * 60
            return Done(day: day, whimID: whim(back, other: other).id, at: now.addingTimeInterval(TimeInterval(offset)))
        }

        func note(_ day: Day, variant: Int, other: Bool = false, salt: Int = 0) -> Note? {
            guard day.hasNote else { return nil }
            let date = today.advanced(by: -day.back)
            let whim = whim(day.back, other: other)
            let lines = Seed.notesByWhim[whim.id.rawValue] ?? Seed.lines[whim.kind] ?? []
            let photos = Seed.photoByWhim[whim.id.rawValue] ?? Seed.photoByKind[whim.kind] ?? []
            let photo = day.photo && !photos.isEmpty ? photos[(salt + day.back + (other ? 1 : 0)) % photos.count] : nil
            return Note(
                id: Note.ID(),
                day: date,
                media: photo.map { .photo(ImageRef($0)) } ?? .card,
                // Past the written lines a friend shares just a photo or a feeling, never a repeat.
                line: day.line && variant < lines.count ? lines[variant] : nil,
                feeling: day.feeling.map(Feeling.preset),
                audience: .friends,
                delivery: .sent
            )
        }
    }

    static let lines: [Kind: [String]] = [
        .reachOut: [
            "Texted Dana for the first time since the move. We're getting dinner.",
            "Sent Mom the photo of the old porch. She called right away.",
            "Voice memo to Theo instead of a text. He sent one back.",
            "Called Grandma just to talk. Forty minutes, no agenda."
        ],
        .sayIt: [
            "Told my brother he was right about the apartment.",
            "Thanked Ms. Ortiz for the reference letter, finally.",
            "Told Jo her laugh makes our meetings better.",
            "Told Sam the haircut was a good call."
        ],
        .stranger: [
            "Met Bean, a very patient puppy. Told his owner he was perfect.",
            "Asked the barista how her day was going. She said nobody asks.",
            "Told the bus driver I liked his playlist.",
            "Asked if I could say hi to her pug. His name is Waffles."
        ],
        .share: [
            "Shared the strawberries from the market.",
            "Brought two coffees and gave one to the new guy.",
            "Lent Priya my favorite book.",
            "Split my lunch with Jordan. He owes me nothing."
        ],
        .wander: [
            "Took the long way past the falls. Worth the wet shoes.",
            "Walked home along the lake instead of the highway.",
            "Ate lunch at the Ethiopian place on 5th.",
            "Found a bookstore I've walked past for two years."
        ]
    ]

    static let photos: [Kind: [String]] = [
        .stranger: ["p237", "p1025", "p837", "p1062"],
        .wander: ["p1035", "p1011"],
        .share: ["p1080"]
    ]

    /// Yours: done on most days in the last three weeks. Today stays open.
    static let myDays: [Day] = [
        Day(back: 1, photo: true, line: true, feeling: .relieved),
        Day(back: 2, line: true, feeling: .awkward),
        Day(back: 4, photo: true, line: true, feeling: .giddy),
        Day(back: 5),
        Day(back: 6, photo: true, line: true, feeling: .lucky),
        Day(back: 7, photo: true, line: true, feeling: .proud),
        Day(back: 9, line: true, feeling: .brave),
        Day(back: 11, photo: true, line: true),
        Day(back: 12),
        Day(back: 13, photo: true, line: true, feeling: .giddy),
        Day(back: 16, line: true, feeling: .relieved),
        Day(back: 18, photo: true, feeling: .lucky)
    ] + olderDays

    /// About three more months before that: done on roughly two days in three, mostly with a feeling,
    /// sometimes a line. Feelings lean giddy, then proud and relieved, so the all-time chart has a shape.
    static let olderDays: [Day] = {
        let feelings: [FeelingPreset] = [
            .giddy, .proud, .giddy, .relieved, .brave, .giddy, .proud, .lucky,
            .relieved, .giddy, .awkward, .proud, .brave, .giddy, .relieved, .lucky
        ]
        return (19 ... 110).compactMap { back in
            guard (back * 37) % 100 < 68 else { return nil }
            let feeling = (back * 13) % 9 == 0 ? nil : feelings[(back * 7) % feelings.count]
            return Day(back: back, photo: back % 9 == 0, line: back % 4 == 0, feeling: feeling)
        }
    }()

    /// Friends: a busy week. Today Maya, Jordan, Leo and Nina shared notes and Sam is done with no note.
    static let friendEntries: [FriendEntry] = {
        // swiftlint:disable identifier_name
        // One letter per friend keeps the week readable as a grid: person, days back, hour, note.
        let m = FakeBackend.maya, j = FakeBackend.jordan, s = FakeBackend.sam, a = FakeBackend.alex
        let l = FakeBackend.leo, t = FakeBackend.theo, n = FakeBackend.nina, o = FakeBackend.ana
        // swiftlint:enable identifier_name
        func e(
            _ person: Person,
            _ back: Int,
            _ hour: Int,
            photo: Bool = false,
            line: Bool = true,
            _ feeling: FeelingPreset? = nil
        ) -> FriendEntry {
            let day = Day(back: back, photo: photo, line: line, feeling: feeling)
            return FriendEntry(person: person, day: day, hour: hour, minute: (hour * 13) % 60)
        }
        return [
            e(m, 0, 9, photo: true, .giddy), e(j, 0, 10, photo: true, .proud), e(s, 0, 11, line: false),
            e(l, 0, 8, .brave), e(n, 0, 7, photo: true, .lucky),
            e(m, 1, 18, photo: true, .relieved), e(j, 1, 12, .awkward), e(t, 1, 16, photo: true, .giddy),
            e(o, 1, 9, .proud), e(a, 1, 20, line: false, .lucky),
            e(m, 2, 10, .brave), e(s, 2, 16, photo: true), e(l, 2, 13, photo: true, .giddy), e(n, 2, 19, .relieved),
            e(j, 3, 11, photo: true, .proud), e(t, 3, 15, .awkward), e(o, 3, 8, photo: true, .lucky), e(a, 3, 17, photo: true),
            e(m, 4, 13, photo: true, .giddy), e(s, 4, 9, .brave), e(n, 4, 14, photo: true, .proud),
            e(j, 5, 11, photo: true), e(l, 5, 18, .relieved), e(o, 5, 12, photo: true, .giddy), e(t, 5, 10, line: false),
            e(m, 6, 9, photo: true, .lucky), e(a, 6, 15, .brave), e(n, 6, 17, photo: true),
            e(m, 7, 9, photo: true), e(s, 7, 15, line: false), e(j, 10, 8), e(m, 12, 19, photo: true), e(m, 17, 12, photo: true)
        ]
    }()
}
