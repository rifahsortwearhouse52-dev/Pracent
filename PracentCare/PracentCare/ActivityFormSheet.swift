import SwiftUI
import SwiftData

/// Add or edit a single routine entry (meal, water, walk, custom task...).
struct ActivityFormSheet: View {
    enum Mode {
        case new
        case edit(RoutineActivity)
    }

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let mode: Mode

    @State private var title: String = ""
    @State private var detail: String = ""
    @State private var category: ActivityCategory = .custom
    @State private var time = Date()
    @State private var didLoad = false

    var body: some View {
        NavigationStack {
            Form {
                Section("What is it?") {
                    TextField("Title, e.g. Evening walk", text: $title)
                    TextField("Note (optional)", text: $detail)
                }

                Section("Type") {
                    Picker("Category", selection: $category) {
                        ForEach(ActivityCategory.allCases.filter { $0 != .medicine }) { item in
                            Label(item.label, systemImage: "circle.fill").tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Time") {
                    DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                }

                Section {
                    Text("You will get a daily notification at this time.")
                        .font(.footnote)
                        .foregroundStyle(Color.subtle)
                }
            }
            .navigationTitle(mode.isNew ? "Add routine" : "Edit routine")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .font(.headline)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        if case let .edit(activity) = mode {
            title = activity.title
            detail = activity.detail
            category = activity.category == .medicine ? .custom : activity.category
            time = activity.timeOn(Date()) ?? Date()
        }
    }

    private func save() {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        let cleanTitle = title.trimmingCharacters(in: .whitespaces)

        switch mode {
        case .new:
            modelContext.insert(
                RoutineActivity(
                    title: cleanTitle,
                    detail: detail,
                    category: category,
                    hour: hour,
                    minute: minute
                )
            )
        case let .edit(activity):
            activity.title = cleanTitle
            activity.detail = detail
            activity.category = category
            activity.hour = hour
            activity.minute = minute
        }
        try? modelContext.save()
        NotificationManager.shared.syncAll(modelContext: modelContext)
        dismiss()
    }
}

extension ActivityFormSheet.Mode {
    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}
