import SwiftUI
import WhimsCore
import WhimsData
import WhimsUI

struct SettingsView: View {
    @Environment(\.services) private var services
    @Environment(AppModel.self) private var app
    @State private var account = Account(me: FakeBackend.justin)
    @State private var loaded = false
    @State private var confirmingDelete = false
    @State private var showingWidgetSteps = false

    var body: some View {
        List {
            Section("Notifications") {
                DatePicker("Daily whim", selection: dailyWhimTime, displayedComponents: .hourAndMinute)
                Toggle("When friends do today's whim", isOn: $account.notifications.friendsDone)
                    .tint(.green)
                Toggle("When someone likes your note", isOn: $account.notifications.nices)
                    .tint(.green)
            }
            Section("Privacy") {
                Picker("Who sees your notes", selection: audience) {
                    Text("Friends").tag(Audience.friends)
                    Text("Only me").tag(Audience.onlyMe)
                }
                NavigationLink("Blocked people") { BlockedView() }
            }
            Section("Whims") {
                Button("Home Screen widget") { showingWidgetSteps = true }
                NavigationLink("References") { ReferencesView() }
            }
            Section("Account") {
                TextField("Name", text: $account.me.name)
                    .onSubmit { Task { try? await services.account.setName(account.me.name) } }
                if account.isSignedIn {
                    Button("Sign out") { Task { try? await services.account.signOut()
                        await reload()
                    } }
                }
                Button("Delete account", role: .destructive) { confirmingDelete = true }
                    .foregroundStyle(.red)
            }
            #if DEBUG
            Section {
                Button("Replay onboarding") { app.replayOnboarding() }
                Button("Reset to fresh data") { app.resetData() }
                Button("Start with no friends") { app.coldStart() }
            } header: {
                Text("Prototype")
            } footer: {
                Text("Only in debug builds. Everything here is fake data kept in memory.")
            }
            #endif
        }
        .whimsType(.bodyLarge)
        .foregroundStyle(Palette.ink)
        .scrollContentBackground(.hidden)
        .background(Ground())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await reload()
            loaded = true
        }
        .onChange(of: account.notifications) { _, new in
            guard loaded else { return }
            Task { try? await services.account.setNotifications(new) }
        }
        .confirmationDialog("Delete your account?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Delete account", role: .destructive) {
                Task {
                    try? await services.account.deleteAccount()
                    app.replayOnboarding()
                }
            }
        } message: {
            Text("Your days, notes and photos are removed for good. Friends stop seeing you.")
        }
        .sheet(isPresented: $showingWidgetSteps) { WidgetStepsSheet() }
    }

    private func reload() async {
        account = await services.account.account()
    }

    private var dailyWhimTime: Binding<Date> {
        Binding {
            Calendar.current.date(
                bySettingHour: account.notifications.dailyWhimMinute / 60,
                minute: account.notifications.dailyWhimMinute % 60,
                second: 0,
                of: .now
            ) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            account.notifications.dailyWhimMinute = (parts.hour ?? 8) * 60 + (parts.minute ?? 0)
        }
    }

    private var audience: Binding<Audience> {
        Binding {
            account.defaultAudience ?? .friends
        } set: { new in
            account.defaultAudience = new
            Task { try? await services.account.setDefaultAudience(new) }
        }
    }
}

private struct BlockedView: View {
    @Environment(\.services) private var services
    @State private var blocked: [Person] = []

    var body: some View {
        List {
            if blocked.isEmpty {
                Text("No one is blocked.").foregroundStyle(Palette.inkSecondary)
            }
            ForEach(blocked) { person in
                HStack {
                    Text(person.name)
                    Spacer()
                    Button("Unblock") {
                        Task {
                            try? await services.account.unblock(person.id)
                            blocked = await services.account.account().blocked
                        }
                    }
                }
            }
        }
        .whimsType(.bodyLarge)
        .scrollContentBackground(.hidden)
        .background(Ground())
        .navigationTitle("Blocked people")
        .task { blocked = await services.account.account().blocked }
    }
}

/// Sources behind the onboarding claims live here, not inline.
struct ReferencesView: View {
    var body: some View {
        List {
            reference(
                "Reaching out is appreciated more than we expect.",
                "Liu, Rim, Min and Min, \"The surprise of reaching out\", 2022. About 5,900 people."
            )
            reference(
                "Thank-you notes mean more to the person who gets them than the writer thinks.",
                "Kumar and Epley, \"Undervaluing gratitude\", Psychological Science, 2018."
            )
            reference(
                "Talking to a stranger feels better than people predict.",
                "Epley and Schroeder, \"Mistakenly seeking solitude\", 2014."
            )
            reference(
                "Small kind acts lift the mood of the person doing them.",
                "Curry et al., a review of 27 studies, 2018."
            )
        }
        .scrollContentBackground(.hidden)
        .background(Ground())
        .navigationTitle("References")
    }

    private func reference(_ title: String, _ source: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).whimsType(.bodyLarge)
            Text(source).whimsType(.caption).foregroundStyle(Palette.inkSecondary)
        }
        .padding(.vertical, 2)
    }
}
