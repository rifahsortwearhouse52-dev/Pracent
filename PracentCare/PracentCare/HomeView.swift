import SwiftUI
import SwiftData

struct HomeView: View {
    @Binding var tabSelection: Int

    @Query(sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)])
    private var activities: [RoutineActivity]

    @State private var now = Date()

    init(tabSelection: Binding<Int>) {
        _tabSelection = tabSelection
        _activities = Query(sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)])
    }

    private var active: [RoutineActivity] {
        activities.filter { $0.isActive }
    }

    private var completedCount: Int {
        active.filter { $0.isCompleted(on: now) }.count
    }

    private var nextActivity: RoutineActivity? {
        let calendar = Calendar.current
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        return active
            .filter { $0.hour * 60 + $0.minute >= nowMinutes && !$0.isCompleted(on: now) }
            .min { $0.hour * 60 + $0.minute < $1.hour * 60 + $1.minute }
    }

    private var progress: Double {
        guard !active.isEmpty else { return 0 }
        return Double(completedCount) / Double(active.count)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: now)
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    private var dailyTip: String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: now) ?? 0
        return FoodData.dailyTips[day % FoodData.dailyTips.count]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                nextReminderCard

                progressCard

                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(title: "Coming up", trailing: "See all")
                    if nextActivitiesAfterNext.isEmpty {
                        Text("Nothing else scheduled for today 🎉")
                            .font(.footnote)
                            .foregroundStyle(Color.subtle)
                    } else {
                        ForEach(nextActivitiesAfterNext) { activity in
                            MiniActivityRow(activity: activity, now: now)
                        }
                    }
                }

                tipCard

                DisclaimerFooter()
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(AppBackground())
        .onAppear { now = Date() }
    }

    private var nextActivitiesAfterNext: [RoutineActivity] {
        guard let next = nextActivity else { return [] }
        return active
            .filter { $0.id != next.id && $0.hour * 60 + $0.minute >= Calendar.current.component(.hour, from: now) * 60 + Calendar.current.component(.minute, from: now) && !$0.isCompleted(on: now) }
            .prefix(3)
            .map { $0 }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting + " 🌿")
                    .font(.subheadline)
                    .foregroundStyle(Color.subtle)
                Text("Today's routine")
                    .font(.title2.bold())
                    .foregroundStyle(Color.ink)
                Text(now.formatted(date: .abbreviated, time: .omitted))
                    .font(.footnote)
                    .foregroundStyle(Color.subtle)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.white)
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.ink.opacity(0.08), radius: 8, y: 3)
                Text("🩺")
                    .font(.title3)
            }
        }
        .padding(.top, 8)
    }

    private var nextReminderCard: some View {
        Group {
            if let next = nextActivity {
                let countdown = Self.countdownText(for: next, from: now)
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("NEXT REMINDER")
                            .font(.caption2.bold())
                            .foregroundStyle(Color.white.opacity(0.75))
                        Text(next.title)
                            .font(.title2.bold())
                            .foregroundStyle(Color.white)
                        if !next.dose.isEmpty {
                            Text(next.dose)
                                .font(.subheadline)
                                .foregroundStyle(Color.white.opacity(0.85))
                        }
                        HStack(spacing: 6) {
                            Image(systemName: "clock.fill")
                                .font(.caption)
                            Text("\(AppTime.text(hour: next.hour, minute: next.minute)) · \(countdown)")
                                .font(.subheadline.bold())
                        }
                        .foregroundStyle(Color.white)
                    }
                    Spacer()
                    Text(next.category.emoji)
                        .font(.system(size: 44))
                        .frame(width: 76, height: 76)
                        .background(Circle().fill(Color.white.opacity(0.18)))
                }
                .padding(22)
                .background(
                    LinearGradient(colors: [.leaf, .leafDark], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                .shadow(color: Color.leaf.opacity(0.35), radius: 16, y: 8)
            } else if !active.isEmpty {
                HStack {
                    Text("All reminders are done for today 🎉")
                        .font(.headline)
                        .foregroundStyle(Color.white)
                    Spacer()
                    Text("✅")
                        .font(.system(size: 36))
                }
                .padding(22)
                .background(
                    LinearGradient(colors: [.leaf, .leafDark], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            } else {
                EmptyStateCard(emoji: "📅", title: "No routine yet", message: "Open the Schedule tab to add your first reminder.")
            }
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's progress")
                    .font(.headline)
                    .foregroundStyle(Color.ink)
                Spacer()
                Text("\(completedCount) of \(active.count) done")
                    .font(.footnote)
                    .foregroundStyle(Color.subtle)
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.leafPale)
                    Capsule()
                        .fill(LinearGradient(colors: [.leaf, .leafDark], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(10, geometry.size.width * progress))
                }
            }
            .frame(height: 10)

            Button {
                tabSelection = 1
            } label: {
                Text("Open full schedule")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.leafDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.leafPale))
            }
        }
        .card()
    }

    private var tipCard: some View {
        HStack(alignment: .top, spacing: 12) {
            EmojiTile(emoji: "💡", tint: .peachSoft)
            VStack(alignment: .leading, spacing: 3) {
                Text("Tip of the day")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ink)
                Text(dailyTip)
                    .font(.footnote)
                    .foregroundStyle(Color.subtle)
            }
            Spacer(minLength: 0)
        }
        .card(tint: .white)
    }

    static func countdownText(for activity: RoutineActivity, from now: Date) -> String {
        guard let fire = activity.timeOn(now) else { return "" }
        let minutes = Int(fire.timeIntervalSince(now) / 60)
        if minutes <= 0 { return "now" }
        if minutes < 60 { return "in \(minutes) min" }
        let hours = minutes / 60
        let rest = minutes % 60
        return rest == 0 ? "in \(hours) hr" : "in \(hours) hr \(rest) min"
    }
}

struct MiniActivityRow: View {
    let activity: RoutineActivity
    let now: Date

    var body: some View {
        HStack(spacing: 12) {
            EmojiTile(emoji: activity.category.emoji, tint: activity.category.tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ink)
                Text(activity.category.label)
                    .font(.caption)
                    .foregroundStyle(Color.subtle)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(AppTime.text(hour: activity.hour, minute: activity.minute))
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.leafDark)
                Text(HomeView.countdownText(for: activity, from: now))
                    .font(.caption2)
                    .foregroundStyle(Color.subtle)
            }
        }
        .card()
    }
}
