import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(tabSelection: $selectedTab)
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)

            ScheduleView()
                .tabItem { Label("Schedule", systemImage: "clock.fill") }
                .tag(1)

            DietView()
                .tabItem { Label("Diet", systemImage: "leaf.fill") }
                .tag(2)

            MedicationsView()
                .tabItem { Label("Medicines", systemImage: "pills.fill") }
                .tag(3)

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(4)
        }
        .tint(.leaf)
        .task {
            SeedData.seedIfNeeded(modelContext: modelContext)
            NotificationManager.shared.checkStatus()
            NotificationManager.shared.syncAll(modelContext: modelContext)
        }
        .onChange(of: scenePhase) { phase in
            // Re-sync daily repeating reminders whenever the app comes to the foreground.
            if phase == .active {
                NotificationManager.shared.syncAll(modelContext: modelContext)
            }
        }
    }
}
