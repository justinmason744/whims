import Foundation
import Observation
import WhimsCore
import WhimsData

/// The services every feature reads from. Features see only the protocols, so the fake backend
/// and the live one are interchangeable.
struct Services: Sendable {
    let days: any DayRepository
    let friends: any FriendsRepository
    let account: any AccountService
    let schedule: Schedule
    let photos: PhotoStore

    /// The prototype: everything in memory, seeded with three weeks of history.
    static func fake(today: WhimDay = WhimDay(now: .now)) -> Services {
        let backend = FakeBackend.seeded(today: today)
        return Services(days: backend, friends: backend, account: backend, schedule: .bundled, photos: PhotoStore())
    }
}

/// Where the app is: onboarding, the splash into the first whim, or the app itself.
@MainActor
@Observable
final class AppModel {
    enum Stage: Equatable {
        case onboarding
        case firstWhim
        case main
    }

    private(set) var services: Services
    var stage: Stage
    /// Bumped to rebuild every feature from scratch, for example after "Reset prototype".
    private(set) var generation = 0
    /// The person picked "Not now" on the widget step.
    var widgetSkippedInOnboarding: Bool {
        didSet { defaults.set(widgetSkippedInOnboarding, forKey: Keys.widgetSkipped) }
    }

    private let defaults: UserDefaults

    init(services: Services = .fake(), defaults: UserDefaults = .standard) {
        self.services = services
        self.defaults = defaults
        stage = defaults.bool(forKey: Keys.onboarded) ? .main : .onboarding
        widgetSkippedInOnboarding = defaults.bool(forKey: Keys.widgetSkipped)
    }

    var today: WhimDay { WhimDay(now: .now) }

    /// Set when this launch went through onboarding. The prototype's friends are seeded, so this
    /// lets the first done flow behave as it would for someone brand new, with no friends yet.
    private(set) var cameThroughOnboarding = false

    func finishOnboarding() {
        defaults.set(true, forKey: Keys.onboarded)
        cameThroughOnboarding = true
        stage = .firstWhim
    }

    func enterApp() {
        stage = .main
    }

    // MARK: Prototype controls

    func replayOnboarding() {
        defaults.set(false, forKey: Keys.onboarded)
        stage = .onboarding
    }

    /// Fresh fake data, today not done yet.
    func resetData() {
        services = .fake(today: today)
        generation += 1
    }

    /// No friends, no history: what a brand-new person sees.
    func coldStart() {
        let backend = FakeBackend()
        services = Services(days: backend, friends: backend, account: backend, schedule: .bundled, photos: services.photos)
        generation += 1
    }

    private enum Keys {
        static let onboarded = "whims.onboarded"
        static let widgetSkipped = "whims.widgetSkipped"
    }
}
