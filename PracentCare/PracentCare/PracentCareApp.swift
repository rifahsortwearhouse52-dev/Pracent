import SwiftUI
import SwiftData

@main
struct PracentCareApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(for: RoutineActivity.self)
    }
}
