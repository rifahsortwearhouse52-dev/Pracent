import SwiftUI
import SwiftData

struct MedicationsView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(
        filter: #Predicate<RoutineActivity> { $0.categoryRaw == "medicine" },
        sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)]
    )
    private var medicines: [RoutineActivity]

    @State private var showAddSheet = false

    init() {
        _medicines = Query(
            filter: #Predicate<RoutineActivity> { $0.categoryRaw == "medicine" },
            sort: [SortDescriptor(\RoutineActivity.hour), SortDescriptor(\RoutineActivity.minute)]
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if medicines.isEmpty {
                        EmptyStateCard(
                            emoji: "💊",
                            title: "No medicine added",
                            message: "Add each medicine with its dose and times — you will get a notification every day at the right moment."
                        )
                        .padding(.top, 16)
                    } else {
                        infoBanner

                        LazyVStack(spacing: 10) {
                            ForEach(medicines) { medicine in
                                MedicineRow(medicine: medicine) {
                                    modelContext.delete(medicine)
                                    try? modelContext.save()
                                    NotificationManager.shared.syncAll(modelContext: modelContext)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(AppBackground())
            .navigationTitle("Medicines")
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
                MedicationFormSheet()
            }
        }
    }

    private var infoBanner: some View {
        HStack(alignment: .top, spacing: 12) {
            EmojiTile(emoji: "⚠️", tint: .roseSoft)
            VStack(alignment: .leading, spacing: 3) {
                Text("Never skip or double a dose")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ink)
                Text("Add medicines exactly as your doctor prescribed. If a reminder is missed, ask your doctor what to do.")
                    .font(.footnote)
                    .foregroundStyle(Color.subtle)
            }
            Spacer(minLength: 0)
        }
        .card(tint: Color(hex: 0xFFF3F1))
    }
}

struct MedicineRow: View {
    let medicine: RoutineActivity
    var onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            EmojiTile(emoji: "💊", tint: .roseSoft, size: 46)

            VStack(alignment: .leading, spacing: 2) {
                Text(medicine.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.ink)
                if !medicine.dose.isEmpty {
                    Text(medicine.dose)
                        .font(.caption)
                        .foregroundStyle(Color.alertRed)
                }
                if !medicine.detail.isEmpty {
                    Text(medicine.detail)
                        .font(.caption2)
                        .foregroundStyle(Color.subtle)
                        .lineLimit(2)
                }
            }
            Spacer()
            Text(AppTime.text(hour: medicine.hour, minute: medicine.minute))
                .font(.footnote.bold())
                .foregroundStyle(Color.leafDark)

            Menu {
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
}
