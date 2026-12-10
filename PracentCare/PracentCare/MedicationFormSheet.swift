import SwiftUI
import SwiftData

/// Add one medicine with any number of daily times.
/// Each time becomes its own reminder entry, all sharing one group.
struct MedicationFormSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var dose = ""
    @State private var notes = ""
    @State private var times: [Date] = [defaultTime()]

    var body: some View {
        NavigationStack {
            Form {
                Section("Medicine") {
                    TextField("Name, e.g. Udiliv 300", text: $name)
                    TextField("Dose, e.g. 1 tablet", text: $dose)
                    TextField("Instructions (optional)", text: $notes)
                }

                Section("Daily times") {
                    ForEach(times.indices, id: \.self) { index in
                        DatePicker(
                            "Time \(index + 1)",
                            selection: Binding(
                                get: { times[index] },
                                set: { times[index] = $0 }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                    }
                    .onDelete { times.remove(atOffsets: $0) }

                    Button {
                        times.append(Self.defaultTime())
                    } label: {
                        Label("Add another time", systemImage: "plus.circle.fill")
                            .foregroundStyle(Color.leaf)
                    }
                    .disabled(times.count >= 6)
                }

                Section {
                    Text("A daily reminder will be created for every time you add.")
                        .font(.footnote)
                        .foregroundStyle(Color.subtle)
                }
            }
            .navigationTitle("Add medicine")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .font(.headline)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || times.isEmpty)
                }
            }
        }
    }

    private static func defaultTime() -> Date {
        Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    }

    private func save() {
        let calendar = Calendar.current
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanDose = dose.trimmingCharacters(in: .whitespaces)
        let group = UUID()

        for time in times {
            modelContext.insert(
                RoutineActivity(
                    title: cleanName,
                    detail: notes,
                    category: .medicine,
                    hour: calendar.component(.hour, from: time),
                    minute: calendar.component(.minute, from: time),
                    dose: cleanDose,
                    groupID: group
                )
            )
        }
        try? modelContext.save()
        NotificationManager.shared.syncAll(modelContext: modelContext)
        dismiss()
    }
}
