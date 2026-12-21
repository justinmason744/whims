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
                NavigationLink {
                    NotePrivacyView()
                } label: {
                    LabeledContent("Who sees what", value: (account.defaultAudience ?? .friends) == .friends ? "Friends" : "Only me")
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
        .contentMargins(.bottom, 96, for: .scrollContent)
        .scrollContentBackground(.hidden)
        .background(Ground())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await reload()
            loaded = true
        }
        .onAppear { if loaded { Task { await reload() } } }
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
