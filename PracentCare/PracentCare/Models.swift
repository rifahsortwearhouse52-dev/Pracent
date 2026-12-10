import Foundation
import SwiftUI
import SwiftData

enum ActivityCategory: String, CaseIterable, Codable, Identifiable {
    case medicine, meal, snack, water, exercise, custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .medicine: return "Medicine"
        case .meal: return "Meal"
        case .snack: return "Snack"
        case .water: return "Water"
        case .exercise: return "Walk / Exercise"
        case .custom: return "Other"
        }
    }

    var emoji: String {
        switch self {
        case .medicine: return "💊"
        case .meal: return "🍽"
        case .snack: return "🍎"
        case .water: return "💧"
        case .exercise: return "🚶"
        case .custom: return "⭐️"
        }
    }

    var tint: Color {
        switch self {
        case .medicine: return .roseSoft
        case .meal: return .peachSoft
        case .snack: return .leafPale
        case .water: return Color(hex: 0xDFEFFA)
        case .exercise: return .mintSoft
        case .custom: return Color(hex: 0xF1EAFB)
        }
    }

    var accent: Color {
        switch self {
        case .medicine: return .alertRed
        case .meal: return Color(hex: 0xE59A3C)
        case .snack: return .leaf
        case .water: return Color(hex: 0x3B9BD8)
        case .exercise: return .leafDark
        case .custom: return Color(hex: 0x8A6BD1)
        }
    }
}

@Model
final class RoutineActivity {
    var id: UUID = UUID()
    /// Shared by all dose entries of one medicine, so they can be deleted together.
    var groupID: UUID = UUID()
    var title: String = ""
    var detail: String = ""
    var categoryRaw: String = ActivityCategory.custom.rawValue
    var hour: Int = 8
    var minute: Int = 0
    var dose: String = ""
    var isActive: Bool = true
    var completedDayStamps: [String] = []
    var createdAt: Date = Date()

    init(
        title: String,
        detail: String = "",
        category: ActivityCategory,
        hour: Int,
        minute: Int,
        dose: String = "",
        groupID: UUID = UUID(),
        isActive: Bool = true
    ) {
        self.id = UUID()
        self.groupID = groupID
        self.title = title
        self.detail = detail
        self.categoryRaw = category.rawValue
        self.hour = hour
        self.minute = minute
        self.dose = dose
        self.isActive = isActive
        self.createdAt = Date()
    }

    var category: ActivityCategory {
        get { ActivityCategory(rawValue: categoryRaw) ?? .custom }
        set { categoryRaw = newValue.rawValue }
    }

    func isCompleted(on date: Date) -> Bool {
        completedDayStamps.contains(Self.dayStamp(for: date))
    }

    func toggleCompleted(on date: Date) {
        let stamp = Self.dayStamp(for: date)
        if let index = completedDayStamps.firstIndex(of: stamp) {
            completedDayStamps.remove(at: index)
        } else {
            completedDayStamps.append(stamp)
        }
    }

    /// Today's fire time for this activity (used for countdowns and sorting).
    func timeOn(_ date: Date) -> Date? {
        Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: date)
    }

    static func dayStamp(for date: Date) -> String {
        let start = Calendar.current.startOfDay(for: date)
        return String(Int(start.timeIntervalSince1970))
    }
}
