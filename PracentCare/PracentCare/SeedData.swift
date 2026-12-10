import Foundation
import SwiftData

enum SeedData {
    /// Fills the routine with a gentle, low-fat day plan the first time the app opens.
    @MainActor
    static func seedIfNeeded(modelContext: ModelContext) {
        let fetch = FetchDescriptor<RoutineActivity>()
        let count = (try? modelContext.fetchCount(fetch)) ?? 0
        guard count == 0 else { return }

        let plan: [(title: String, detail: String, category: ActivityCategory, hour: Int, minute: Int)] = [
            ("Breakfast", "Oatmeal with banana · or thin vegetable khichuri", .meal, 8, 0),
            ("Water", "Drink a full glass of water", .water, 10, 30),
            ("Morning fruit", "Ripe banana or papaya", .snack, 11, 0),
            ("Lunch", "White rice · steamed vegetables · boiled chicken or steamed white fish", .meal, 13, 0),
            ("Afternoon snack", "Whole-wheat toast · small plain low-fat yogurt", .snack, 16, 30),
            ("Light early dinner", "Vegetable khichuri · egg whites", .meal, 19, 0),
            ("Evening walk", "Slow 10–15 minute walk", .exercise, 20, 0),
            ("Water", "Drink a full glass of water", .water, 21, 0),
        ]

        for item in plan {
            modelContext.insert(
                RoutineActivity(
                    title: item.title,
                    detail: item.detail,
                    category: item.category,
                    hour: item.hour,
                    minute: item.minute
                )
            )
        }
        try? modelContext.save()
    }
}
