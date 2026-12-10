import SwiftUI
import SwiftData

struct ScheduleView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)])
    private var activities: [RoutineActivity]

    @State private var showAddSheet = false
    @State private var editingActivity: RoutineActivity?
    @State private var now = Date()

    init() {
        _activities = Query(sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)])
    }

    var body: some View {
        NavigationStack {
            Group {
                if activities.isEmpty {
                    ScrollView {
                        EmptyStateCard(
                            emoji: "⏰",
                            title: "Your routine is empty",
                            message: "Add meals, medicine, water breaks and walks — the app will remind you at the right time every day."
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(activities) { activity in
                                ActivityRow(
                                    activity: activity,
                                    now: now,
                                    onToggle: { activity.toggleCompleted(on: now); try? modelContext.save() },
                                    onEdit: { editingActivity = activity },
                                    onDelete: { delete(activity) }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(AppBackground())
            .navigationTitle("Daily Schedule")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.leaf)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                ActivityFormSheet(mode: .new)
            }
            .sheet(item: $editingActivity) { activity in
                ActivityFormSheet(mode: .edit(activity))
            }
            .onAppear { now = Date() }
        }
    }

    private func delete(_ activity: RoutineActivity) {
        modelContext.delete(activity)
        try? modelContext.save()
        NotificationManager.shared.syncAll(modelContext: modelContext)
    }
}

struct ActivityRow: View {
    let activity: RoutineActivity
    let now: Date
    var onToggle: () -> Void
    var onEdit: () -> Void
    var onDelete: () -> Void

    private var isDone: Bool { activity.isCompleted(on: now) }

    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 12) {
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .strokeBorder(isDone ? Color.leaf : Color.subtle.opacity(0.35), lineWidth: 2)
                            .frame(width: 30, height: 30)
                        if isDone {
                            Circle()
                                .fill(Color.leaf)
                                .frame(width: 30, height: 30)
                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color.white)
                        }
                    }
                }
                .buttonStyle(.plain)

                EmojiTile(emoji: activity.category.emoji, tint: activity.category.tint)

                VStack(alignment: .leading, spacing: 2) {
                    Text(activity.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.ink)
                        .strikethrough(isDone, color: Color.subtle)
                    Group {
                        if activity.category == .medicine, !activity.dose.isEmpty {
                            Text(activity.dose)
                        } else {
                            Text(activity.detail.isEmpty ? activity.category.label : activity.detail)
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(Color.subtle)
                    .lineLimit(1)
                }
                Spacer()
                Text(AppTime.text(hour: activity.hour, minute: activity.minute))
                    .font(.footnote.bold())
                    .foregroundStyle(isDone ? Color.subtle : Color.leafDark)

                Menu {
                    Button(action: onEdit) {
                        Label("Edit", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: onDelete) {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.subheadline)
                        .foregroundStyle(Color.subtle)
                        .frame(width: 28, height: 28)
                }
            }
            .card()
        }
        .buttonStyle(.plain)
    }
}
