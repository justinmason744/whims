/// Something the app may ask for, at most once.
public enum Ask: String, CaseIterable, Codable, Hashable, Sendable {
    /// "Whims are better with a friend": right after the first whim, if you have no friends yet.
    case invite
    case signIn
    case notifications
    case widget
}

/// The moment the app checks whether to ask.
public enum AskMoment: Hashable, Sendable {
    case appLaunch
    /// The hold finished and the note sheet (if any) has closed.
    case doneFlowFinished
    /// The person opened friends or tried to add one.
    case friendsOpened
}

/// Everything the ask policy reads. The app keeps `asked` up to date when it shows an ask.
public struct AskState: Hashable, Sendable {
    public var today: WhimDay
    public var doneDays: Set<WhimDay>
    public var isSignedIn: Bool
    /// The system notification prompt has never been answered.
    public var notificationsUndecided: Bool
    public var widgetSkippedInOnboarding: Bool
    public var hasWidget: Bool
    public var hasFriends: Bool
    /// The whim day each ask was shown on.
    public var asked: [Ask: WhimDay]

    public init(
        today: WhimDay,
        doneDays: Set<WhimDay>,
        isSignedIn: Bool,
        notificationsUndecided: Bool,
        widgetSkippedInOnboarding: Bool,
        hasWidget: Bool,
        hasFriends: Bool = false,
        asked: [Ask: WhimDay] = [:]
    ) {
        self.today = today
        self.doneDays = doneDays
        self.isSignedIn = isSignedIn
        self.notificationsUndecided = notificationsUndecided
        self.widgetSkippedInOnboarding = widgetSkippedInOnboarding
        self.hasWidget = hasWidget
        self.hasFriends = hasFriends
        self.asked = asked
    }
}

/// When to ask for sign-in, notifications and the widget.
///
/// - Never at launch, and at most one ask per whim day.
/// - An invite after the first done day (only with no friends yet), then sign-in, notifications
///   and the widget on the following done days (only if it was skipped in onboarding and still isn't added). Each ask shows once.
/// - If an ask is missed on its day, it moves to the next done day and the rest follow.
/// - Opening friends while signed out always needs sign-in: that is a gate the person
///   asked for, not a prompt, so the daily cap does not apply.
public enum AskPolicy {
    public static func ask(at moment: AskMoment, given state: AskState) -> Ask? {
        switch moment {
        case .appLaunch:
            return nil
        case .friendsOpened:
            return state.isSignedIn ? nil : .signIn
        case .doneFlowFinished:
            guard state.doneDays.contains(state.today),
                  !state.asked.values.contains(state.today) else { return nil }
            let doneDayCount = state.doneDays.count { $0 <= state.today }
            return Ask.allCases.first { ask in
                state.asked[ask] == nil && doneDayCount >= ask.earliestDoneDay && ask.isRelevant(in: state)
            }
        }
    }
}

private extension Ask {
    var earliestDoneDay: Int {
        switch self {
        case .invite: 1
        case .signIn: 1
        case .notifications: 2
        case .widget: 3
        }
    }

    func isRelevant(in state: AskState) -> Bool {
        switch self {
        case .invite: !state.hasFriends
        case .signIn: !state.isSignedIn
        case .notifications: state.notificationsUndecided
        case .widget: state.widgetSkippedInOnboarding && !state.hasWidget
        }
    }
}
